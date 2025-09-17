import logging
from db.database import get_connection

logging.basicConfig(level=logging.INFO)

SCHEMA = "company_schema"

MAX_LOAD = 5  # max number leads per sales_agent

def fetch_unassigned_leads(conn, limit=50):
    """Fetches leads without an assigned sales agent"""
    with conn.cursor() as cur:
        cur.execute(f"""
            SELECT l.id_lead, l.id_lead_source, ls.id_business_line
            FROM {SCHEMA}.leads l
            JOIN {SCHEMA}.lead_sources ls ON l.id_lead_source = ls.id_lead_source
            WHERE l.id_sales_agent IS NULL
            ORDER BY l.created_at ASC
            LIMIT %s
        """, (limit,))
        return cur.fetchall()

def find_active_agents(conn, business_line_id):
    """Finds active agents in the business line"""
    with conn.cursor() as cur:
        cur.execute(f"""
            SELECT sa.id_sales_agent
            FROM {SCHEMA}.sales_agents_business_lines sab
            JOIN {SCHEMA}.sales_agents sa ON sab.id_sales_agent = sa.id_sales_agent
            WHERE sab.id_business_line = %s
              AND sab.is_active = TRUE
              AND sa.is_active = TRUE
        """, (business_line_id,))
        return [row[0] for row in cur.fetchall()]

def get_agent_loads(conn, agent_ids):
    """Current load of each agent"""
    if not agent_ids:
        return {}
    with conn.cursor() as cur:
        cur.execute(f"""
            SELECT id_sales_agent, COUNT(*) 
            FROM {SCHEMA}.leads
            WHERE id_sales_agent = ANY(%s)
            GROUP BY id_sales_agent
        """, (agent_ids,))
        loads = {row[0]: row[1] for row in cur.fetchall()}
    for agent in agent_ids:
        loads.setdefault(agent, 0)
    return loads

def assign_lead(conn, lead_id, agent_id, business_line_id):
    """Assigns a lead to an agent and records it in the lead_assignments table"""
    with conn.cursor() as cur:
        cur.execute(f"""
            INSERT INTO {SCHEMA}.lead_assignments
                (id_lead, id_sales_agent, id_business_line, assigned_by, is_active)
            VALUES (%s, %s, %s, %s, TRUE)
        """, (lead_id, agent_id, business_line_id, "assigner_script"))

        cur.execute(f"""
            UPDATE {SCHEMA}.leads
            SET id_sales_agent = %s
            WHERE id_lead = %s
        """, (agent_id, lead_id))

def process_batch(limit=50):
    conn = get_connection()
    try:
        leads = fetch_unassigned_leads(conn, limit)
        logging.info(f"Unassigned {len(leads)} leads found")

        assigned_count = 0
        skipped_count = 0

        for lead_id, _, business_line_id in leads:
            agents = find_active_agents(conn, business_line_id)
            if not agents:
                logging.warning(f"No agents available for lead {lead_id} in business line {business_line_id}")
                skipped_count += 1
                continue

            loads = get_agent_loads(conn, agents)

            eligible_agents = [a for a in agents if loads[a] < MAX_LOAD]

            if not eligible_agents:
                logging.warning(f"All agents in business line {business_line_id} have reached the maximum load ({MAX_LOAD})")
                skipped_count += 1
                continue

            chosen_agent = min(eligible_agents, key=lambda a: (loads[a], a))
            assign_lead(conn, lead_id, chosen_agent, business_line_id)
            logging.info("\n" + "-"*40)
            logging.info(f"Lead {lead_id} assigned to agent {chosen_agent} (current load={loads[chosen_agent]})")
            logging.info("-"*40 + "\n") 
            assigned_count += 1

        conn.commit()
        logging.info(f"Batch finished: {assigned_count} assigned, {skipped_count} pending")
    except Exception as e:
        conn.rollback()
        logging.error(f"Error assigning lead: {e}")
        raise
    finally:
        conn.close()

if __name__ == "__main__":
    conn = get_connection()

    # loggin for test
    print("Unassigned leads:")
    print(fetch_unassigned_leads(conn))

    print("Active agents in business line 1:")
    print(find_active_agents(conn, 1))

    print("Loads of RE001 and IN001:")
    print(get_agent_loads(conn, ['RE001', 'IN001']))

    process_batch(limit=20)
    conn.close()
