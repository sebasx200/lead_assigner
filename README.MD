# Lead Assigner

**Author:** Sebastián Palacio García

---

**Database used:** PostgreSQL 16:bullseye

---

A small system to assign incoming leads to sales agents across multiple business lines.

## 📦 Deliverables for the technical test

- `/db/schema.sql` — DDL (database schema with tables, constraints, sequences, drops).
- `/db/data.sql` — Optional seed data for testing with deletions and inserts.
- `/src/assigner.py` — Python assignment logic under work load balancing.
- `README.md` — this document: assumptions, design choices, setup, run/stop instructions, queries, and optional seed data.

---

## 📦 Another essential files.

- `/db/database.py` — to handle database connections and queries.
- `docker-compose.yml` — to set up the PostgreSQL database and run the DDL script to create the schema.
- `.gitignore` — to ignore unnecessary files.
- `requirements.txt` — to list Python dependencies.

---

## ⚙️ Assumptions for Lead Assignment

To **assign leads to sales agents efficiently** while respecting business rules and operational limits.  
This section breaks down the assumptions by logical blocks for clarity.

### 🔹 Unassigned Leads

- Only leads **without an assigned sales agent** are considered (`id_sales_agent IS NULL`).
- Leads are processed in **chronological order** (`ORDER BY created_at ASC`) to ensure fairness.
- Limitation: the script fetches a maximum of `limit` leads per batch (default 50).
- Assumption: leads cannot be assigned if there are **no active agents** in the corresponding business line.

### 🔹 Active Agents

- Only agents marked as active in the system (`sa.is_active = TRUE` and `sab.is_active = TRUE`) are eligible.
- Each agent must belong to the **specific business line** of the lead.
- If no active agents are found, the lead is **skipped** and a warning is logged.

### 🔹 Maximum Load per Agent

- Each agent has a **maximum number of leads** they can handle simultaneously (`MAX_LOAD`, default 3).
- Only agents **below this threshold** are considered eligible for assignment.
- If all agents exceed `MAX_LOAD`, the lead is **skipped** and a warning is logged.
- This ensures a **balanced workload** among agents and prevents overloading.

### 🔹 Agent Selection

- Among eligible agents, the lead is assigned to the agent with the **lowest current load**.
- If multiple agents share the same load, the agent with the **lowest ID** is chosen to ensure deterministic behavior.
- This strategy maintains **fair distribution** and avoids bias in assignment.

### 🔹 Assignment Recording

- Every assignment is **logged in the `lead_assignments` table** to maintain traceability.
- The lead record itself is updated with the assigned agent (`id_sales_agent`).

---

✅ **Summary:**  
By enforcing rules on **active agents, maximum load, chronological processing, and fair selection**, the script guarantees that leads are assigned **efficiently, fairly, and transparently**.  
Warnings are logged for exceptional cases (no agents, max load reached), ensuring operators are aware of skipped leads.

## 🗂️ Repository Structure

```plaintext
├── db/
│ └── schema.sql
├── src/
│ └── assigner.py
└── README.md
```

---

## 🗄️ Database Explanation

- ### 🔹 Schema creation

```sql
CREATE SCHEMA IF NOT EXISTS company_schema;
```

The database schema is defined in [`/db/schema.sql`](./db/schema.sql).  
It starts with the creation of a dedicated schema and ensures a clean state before creating new tables.

---

- ### 🗄️ Database Reset (Drop Existing Tables)

Before creating the tables, the script ensures a **clean environment** by removing any existing tables.  
This avoids conflicts with old versions of the schema and guarantees that constraints and references are rebuilt properly.

### 🔹 Example

```sql
DROP TABLE IF EXISTS company_schema.leads CASCADE;
```

## Database Tables

- ### 🔹 Table: `business_lines`

**Attributes:**

- **`id_business_line (NUMERIC(3))`**  
  Unique identifier for each business line. Using a small numeric type is enough (up to 999 lines) and keeps it lightweight.

- **`name (VARCHAR(50))`**  
  Short, descriptive name of the business line (e.g., _Credits_, _Insurance_). Limited to 50 characters to enforce consistency.

- **`description (VARCHAR(255))`**  
  Longer description providing more detail about the business line. The 255-character length is standard and flexible.

- **`is_active (BOOLEAN)`**  
  Status flag to indicate whether the business line is active. A boolean is chosen for simplicity and to support **soft deactivation** instead of deleting rows.

---

- ### 🔹 Table: `sales_agents`

**Attributes:**

- **`id_sales_agent (VARCHAR(15))`**  
  Unique identifier for each sales agent. A string type is used to allow flexibility (e.g., codes like _A001_, _EMP123_).

- **`name (VARCHAR(50))`**  
  Agent’s first name. Limited to 50 characters to keep entries concise.

- **`first_surname (VARCHAR(50))`**  
  First surname of the agent, important in contexts where surnames are used for identification.

- **`second_surname (VARCHAR(50))`**  
  Optional second surname to support naming conventions in regions where two family names are common.

- **`email (VARCHAR(255))`**  
  Contact email. The length of 255 characters is standard and accommodates long email addresses. It will also be constrained as **unique** to avoid duplicates.

- **`phone (VARCHAR(20))`**  
  Contact phone number. Limited to 20 characters to support international dialing codes and formatting.

- **`is_active (BOOLEAN)`**  
  Indicates whether the agent is active and eligible to receive leads. A boolean allows **soft deactivation** without removing records.

---

- ### 🔹 Table: `sales_agents_business_lines`

**Attributes:**

- **`id_sales_agent (VARCHAR(15))`**  
  Identifier of the sales agent. References the primary key in the `sales_agents` table, ensuring only valid agents can be linked.

- **`id_business_line (NUMERIC(3))`**  
  Identifier of the business line. References the `business_lines` table, creating a many-to-many relationship between agents and business lines.

- **`assigned_at (TIMESTAMP DEFAULT NOW())`**  
  Records the exact date and time when the agent was assigned to the business line. The default value `NOW()` automatically captures when the record is created.

- **`is_active (BOOLEAN)`**  
  Flag to indicate whether the assignment between the agent and the business line is currently active. This allows **soft removal** of assignments without deleting history.

---

- ### 🔹 Table: `leads`

**Attributes:**

- **`id_lead (NUMERIC(5))`**  
  Unique identifier for each lead. Supports up to 99,999 leads, which is enough for most medium-sized organizations.

- **`name (VARCHAR(100))`**  
  Lead’s first name. Allowed up to 100 characters to accommodate longer names.

- **`first_surname (VARCHAR(50))`**  
  First surname of the lead, useful for identification and personalization.

- **`second_surname (VARCHAR(50))`**  
  Optional second surname to support naming conventions in cultures where two family names are common.

- **`email (VARCHAR(255))`**  
  Contact email of the lead. Limited to 255 characters, which is the standard maximum for email addresses.  
  It is also constrained as **unique**, preventing duplicate registrations.

- **`phone (VARCHAR(20))`**  
  Contact phone number, with 20 characters to allow international formats and special characters (+, -, spaces).

- **`created_at (TIMESTAMP DEFAULT NOW())`**  
  Date and time when the lead was created. Defaults to the current timestamp, ensuring automatic tracking of lead entry.

- **`id_sales_agent (VARCHAR(15))`**  
  References the assigned sales agent. Nullable at creation, since leads may start unassigned and later be distributed by the assigner.

- **`id_lead_source (NUMERIC(3))`**  
  References the origin of the lead (e.g., landing page, marketing campaign). Links to the `lead_sources` table to identify the business line indirectly.

- **`id_lead_status (NUMERIC(2))`**  
  References the current status of the lead (e.g., new, contacted, closed). Links to the `lead_statuses` table for consistency and normalization.

---

- ### 🔹 Table: `lead_sources`

**Attributes:**

- **`id_lead_source (NUMERIC(3))`**  
  Unique identifier for each lead source. Supports up to 999 possible sources, enough for multiple marketing campaigns or channels.

- **`name (VARCHAR(50))`**  
  Descriptive name of the lead source (e.g., _Landing Page_, _Facebook Ads_, _Referral_). Limited to 50 characters to maintain consistency.

- **`id_business_line (NUMERIC(3))`**  
  Foreign key referencing the `business_lines` table.  
  This establishes a direct connection between the lead source and its business line, ensuring that every lead is linked to the correct area of the company.

---

- ### 🔹 Table: `lead_statuses`

**Attributes:**

- **`id_lead_status (NUMERIC(2))`**  
  Unique identifier for each lead status. With two digits, it allows up to 99 different statuses, which is sufficient for most sales processes.

- **`name (VARCHAR(50))`**  
  Descriptive name of the status (e.g., _New_, _Contacted_, _In Progress_, _Closed Won_, _Closed Lost_).  
  Limited to 50 characters to keep the values standardized and clear.

---

- ### 🔹 Table: `lead_assignments`

The main purpose of this table is to provide **full traceability** of lead assignments.  
Every time a lead is assigned or reassigned, a new record is stored here, ensuring a complete history of who received the lead, when, and under which conditions.

**Attributes:**

- **`id_lead_assignment (NUMERIC(10))`**  
  Unique identifier for each assignment event. Allows up to 10 digits to store a very large number of historical records.

- **`id_lead (NUMERIC(5))`**  
  References the lead being assigned. Connects directly to the `leads` table to track which lead was affected.

- **`id_sales_agent (VARCHAR(15))`**  
  Identifies the sales agent who received the lead. Ensures accountability for each assignment.

- **`id_business_line (NUMERIC(3))`**  
  Identifies the business line related to the assignment. Keeps consistency with the agent’s eligibility for specific business lines.

- **`assigned_at (TIMESTAMP NOT NULL DEFAULT now())`**  
  Records the exact moment the assignment happened. Defaulting to `NOW()` guarantees precise time-tracking automatically.

- **`assigned_by (VARCHAR(100))`**  
  Stores who or what performed the assignment (e.g., _system_, _admin_, or the scheduler). Adds transparency and auditability.

- **`previous_sales_agent (VARCHAR(15))`**  
  Optionally records the agent who previously owned the lead, useful when reassignments occur.

- **`is_active (BOOLEAN)`**  
  Indicates if the assignment is currently active. This allows distinguishing between current and historical assignments without deleting data.

---

## ⚙️ Sequences, Keys, and Constraints

The schema includes additional definitions to ensure **data integrity, uniqueness, and automation**.  
This section is divided into smaller logical blocks for clarity and maintainability.

### 🔹 Sequences

- Each main table (`business_lines`, `leads`, `lead_sources`, `lead_statuses`, `lead_assignments`) has its own **sequence**.
- Purpose: automatically generate incremental IDs without manual handling.
- Keeping sequences **separated** per table prevents conflicts and ensures IDs remain unique within their own domain.

### 🔹 Primary Keys

- Every table has a **primary key** constraint to guarantee unique identification of rows.
- Composite primary keys (e.g., in `sales_agents_business_lines`) enforce uniqueness across relationships.

### 🔹 Foreign Keys

- Establish **relationships** between tables (e.g., a lead → source, agent, business line).
- Using `ON DELETE CASCADE` ensures that related records are cleaned automatically if a parent record is deleted.
- Separation makes it clear which references exist between entities.

### 🔹 NOT NULL Constraints

- Attributes that must always have a value (e.g., `name`, `email`, `created_at`).
- Purpose: guarantee that essential business data is never left undefined.

### 🔹 UNIQUE Constraints

- Prevent duplicate records where uniqueness is critical (e.g., `email` for sales agents and leads).
- This enforces real-world business rules like one email = one person/lead.

---

✅ **Summary:**  
By splitting the schema into **sequences, primary keys, foreign keys, NOT NULL, and UNIQUE constraints**, the script is modular, easier to maintain, and enforces **data integrity at multiple levels**. This structure also improves readability for developers and ensures consistency during schema evolution.

## ⚙️ Lead Assignment Script Overview

- `/src/assigner.py` — Python assignment logic under work load balancing.

This script is responsible for **automatically assigning unassigned leads to active sales agents** based on business rules and agent capacity.  
The explanation is broken down into logical blocks for clarity and maintainability.

---

### 🔹 Configuration & Constants

- `SCHEMA = "company_schema"`  
  Defines the database schema used for all queries.
- `MAX_LOAD = 3`  
  Sets the **maximum number of leads** a sales agent can handle simultaneously.
- Logging is configured at `INFO` level to provide visibility into operations and warnings.

---

### 🔹 Fetching Unassigned Leads

Function: `fetch_unassigned_leads(conn, limit=50)`

- Retrieves leads **without a sales agent assigned** (`id_sales_agent IS NULL`).
- Joins `lead_sources` to get the corresponding **business line**.
- Orders by creation date to **prioritize older leads**.
- Limits the number of leads per batch (default 50).

Purpose: ensures that the script only processes eligible leads in a controlled, predictable order.

---

### 🔹 Finding Active Agents

Function: `find_active_agents(conn, business_line_id)`

- Fetches all sales agents who are:
  - **Active in the system** (`sa.is_active = TRUE`).
  - **Active in the business line** of the lead (`sab.is_active = TRUE`).
- Returns a list of eligible agent IDs.

Purpose: only active and relevant agents can be assigned leads.

---

### 🔹 Calculating Agent Loads

Function: `get_agent_loads(conn, agent_ids)`

- Computes the **current number of leads assigned** to each agent.
- Ensures that agents with no leads are counted as `0`.
- Returns a dictionary mapping `agent_id → current_load`.

Purpose: helps to **balance workload** and prevent overloading any single agent.

---

### 🔹 Assigning a Lead

Function: `assign_lead(conn, lead_id, agent_id, business_line_id)`

- Inserts a record in `lead_assignments` to maintain **traceability**.
- Updates the `leads` table with the **assigned sales agent**.
- Assumes the script runs inside a **transaction** to ensure atomicity.

Purpose: guarantees both **recording and updating** of lead assignments.

---

### 🔹 Processing a Batch

Function: `process_batch(limit=50)`

1. Fetch unassigned leads.
2. For each lead:
   - Find active agents for its business line.
   - Skip the lead if no agents are available.
   - Check current agent loads and filter **eligible agents** below `MAX_LOAD`.
   - Skip if all agents reached the maximum load.
   - Select the agent with **lowest load** (tie-breaker: lowest `id_sales_agent`).
   - Assign the lead and log the operation.
3. Commit the transaction if all assignments succeed; otherwise, rollback.
4. Log **summary statistics** for assigned and skipped leads.

Purpose: ensures **fair, efficient, and auditable assignment** of leads in batches.

---

### 🔹 Script Entry Point

- The script can be run directly to:
  - Display **unassigned leads**.
  - Show **active agents** for a sample business line.
  - Check **current agent loads**.
  - Process a **batch of leads** (default or specified limit).

✅ **Summary:**  
This script automates lead assignment by combining **agent activity, business line relevance, and load balancing**.  
Logging and transactional handling provide **visibility and reliability**, ensuring consistent and fair lead distribution.
