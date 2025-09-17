import random
import time
import logging
from faker import Faker
from db.database import get_connection
from src.assigner import process_batch

fake = Faker("es_ES")  # testing data in spanish
logging.basicConfig(level=logging.INFO)

SCHEMA = "company_schema"

def generate_leads(n=5):
    """Inserts n simulated leads into the database"""
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            for _ in range(n):
                name = fake.first_name()
                surname = fake.last_name()
                email = fake.unique.email()
                phone = fake.msisdn()
                lead_source_id = random.randint(1, 20) # according to the database data loaded with the seed
                lead_status_id = 1 # stands for 'new' in the lead_statuses table
                cur.execute(f"""
                    INSERT INTO {SCHEMA}.leads
                        (name, first_surname, email, phone, id_lead_source, id_lead_status, created_at)
                    VALUES (%s, %s, %s, %s, %s, %s, NOW())
                """, (name, surname, email, phone, lead_source_id, lead_status_id))
        conn.commit()
        logging.info("\n" + "-"*40)
        logging.info(f"New {n} leads generated")
        logging.info("-"*40 + "\n") 
    except Exception as e:
        conn.rollback()
        logging.error("\n" + "-"*40)
        logging.error(f"Error generating leads: {e}", exc_info=True)
        logging.error("-"*40 + "\n")
    finally:
        conn.close()

def generate_random_leads():
    """Decide how many leads to generate and create them."""
    n_leads = random.randint(3, 8)  # can be changed
    generate_leads(n_leads)
    logging.info(f"Generated {n_leads} leads")

def assign_leads():
    """Assign unassigned leads to sales reps."""
    process_batch(limit=50)
    logging.info("Processed lead assignment for this cycle")

def simulate_cycle():
    """Simulates a cycle: generate leads + assign them"""
    logging.info("\n" + "="*50)
    logging.info("Starting new simulation cycle")
    generate_leads(random.randint(3, 8))
    process_batch(limit=50)
    logging.info("Cycle completed")
    logging.info("="*50 + "\n")

def run_simulation():
    """Run the simulation every 30s until user stops it"""
    logging.info("🚀 Starting lead simulation (Ctrl+C to stop)...")
    try:
        while True:
            simulate_cycle()
            time.sleep(30)
    except KeyboardInterrupt:
        logging.info("Simulation stopped by user")

if __name__ == "__main__":
    run_simulation()
