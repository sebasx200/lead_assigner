CREATE SCHEMA IF NOT EXISTS company_schema;

-- DROP EXISTING TABLES

DROP TABLE IF EXISTS company_schema.leads CASCADE;
DROP TABLE IF EXISTS company_schema.lead_assignments CASCADE;
DROP TABLE IF EXISTS company_schema.sales_agents_business_lines CASCADE;
DROP TABLE IF EXISTS company_schema.lead_sources CASCADE;
DROP TABLE IF EXISTS company_schema.lead_statuses CASCADE;
DROP TABLE IF EXISTS company_schema.business_lines CASCADE;
DROP TABLE IF EXISTS company_schema.sales_agents CASCADE;

-- CREATE TABLES

-- business_lines

CREATE TABLE company_schema.business_lines (
    id_business_line NUMERIC(3),
    name             VARCHAR(50),
    description      VARCHAR(255),
    is_active        BOOLEAN
);

-- sales_agents

CREATE TABLE company_schema.sales_agents (
    id_sales_agent   VARCHAR(15),
    name             VARCHAR(50),
    first_surname    VARCHAR(50),
    second_surname   VARCHAR(50),
    email            VARCHAR(255),
    phone            VARCHAR(20),
    is_active        BOOLEAN
);

-- sales_agents_business lines

CREATE TABLE company_schema.sales_agents_business_lines (
    id_sales_agent   VARCHAR(15),
    id_business_line NUMERIC(3),
    assigned_at      TIMESTAMP DEFAULT NOW(),
    is_active        BOOLEAN
);

-- leads

CREATE TABLE company_schema.leads (
    id_lead        NUMERIC(5),
    name           VARCHAR(100),
    first_surname  VARCHAR(50),
    second_surname VARCHAR(50),
    email          VARCHAR(255),
    phone          VARCHAR(20),
    created_at     TIMESTAMP DEFAULT NOW(),
    id_sales_agent VARCHAR(15),
    id_lead_source NUMERIC(3),
    id_lead_status NUMERIC(2)
);

-- lead_sources

CREATE TABLE company_schema.lead_sources(
    id_lead_source   NUMERIC(3),
    name             VARCHAR(50),
    id_business_line NUMERIC(3)
);

-- lead_statuses

CREATE TABLE company_schema.lead_statuses(
    id_lead_status NUMERIC(2),
    name           VARCHAR(50)
);

CREATE TABLE company_schema.lead_assignments (
    id_lead_assignment NUMERIC(10),
    id_lead NUMERIC(5),
    id_sales_agent VARCHAR(15),
    id_business_line NUMERIC(3),
    assigned_at TIMESTAMP NOT NULL DEFAULT now(),
    assigned_by VARCHAR(100),
    previous_sales_agent VARCHAR(15),
    is_active BOOLEAN
);

-- DROP, CREATE AND APPLY SEQUENCES

DROP SEQUENCE IF EXISTS company_schema.business_line_id_seq;
DROP SEQUENCE IF EXISTS company_schema.lead_id_seq;
DROP SEQUENCE IF EXISTS company_schema.lead_source_id_seq;
DROP SEQUENCE IF EXISTS company_schema.lead_status_id_seq;
DROP SEQUENCE IF EXISTS company_schema.lead_assignment_id_seq;

CREATE SEQUENCE company_schema.business_line_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE company_schema.lead_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE company_schema.lead_source_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE company_schema.lead_status_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE company_schema.lead_assignment_id_seq START WITH 1 INCREMENT BY 1;

ALTER TABLE company_schema.business_lines
    ALTER COLUMN id_business_line SET DEFAULT nextval('company_schema.business_line_id_seq');

ALTER TABLE company_schema.leads
    ALTER COLUMN id_lead SET DEFAULT nextval('company_schema.lead_id_seq');

ALTER TABLE company_schema.lead_sources
    ALTER COLUMN id_lead_source SET DEFAULT nextval('company_schema.lead_source_id_seq');

ALTER TABLE company_schema.lead_statuses
    ALTER COLUMN id_lead_status SET DEFAULT nextval('company_schema.lead_status_id_seq');

ALTER TABLE company_schema.lead_assignments
    ALTER COLUMN id_lead_assignment SET DEFAULT nextval('company_schema.lead_assignment_id_seq');

-- PRIMARY KEY CONSTRAINTS

ALTER TABLE company_schema.business_lines ADD CONSTRAINT business_lines_pk PRIMARY KEY (id_business_line);
ALTER TABLE company_schema.sales_agents ADD CONSTRAINT sales_agents_pk PRIMARY KEY (id_sales_agent);
ALTER TABLE company_schema.sales_agents_business_lines ADD CONSTRAINT sales_agents_business_lines_pk PRIMARY KEY (id_sales_agent, id_business_line);
ALTER TABLE company_schema.leads ADD CONSTRAINT leads_pk PRIMARY KEY (id_lead);
ALTER TABLE company_schema.lead_sources ADD CONSTRAINT lead_sources_pk PRIMARY KEY (id_lead_source);
ALTER TABLE company_schema.lead_statuses ADD CONSTRAINT lead_statuses_pk PRIMARY KEY (id_lead_status);
ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_pk PRIMARY KEY (id_lead_assignment);

-- FOREIGN KEY CONSTRAINTS

ALTER TABLE company_schema.sales_agents_business_lines
    ADD CONSTRAINT sa_agent_busi_lines_sa_fk FOREIGN KEY (id_sales_agent)
    REFERENCES company_schema.sales_agents (id_sales_agent)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.sales_agents_business_lines
    ADD CONSTRAINT sa_agent_busi_lines_bl_fk FOREIGN KEY (id_business_line)
    REFERENCES company_schema.business_lines (id_business_line)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.lead_sources
    ADD CONSTRAINT lead_sources_business_lines_fk FOREIGN KEY (id_business_line)
    REFERENCES company_schema.business_lines (id_business_line)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.leads
    ADD CONSTRAINT leads_sales_agents_fk FOREIGN KEY (id_sales_agent)
    REFERENCES company_schema.sales_agents (id_sales_agent)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.leads
    ADD CONSTRAINT leads_lead_sources_fk FOREIGN KEY (id_lead_source)
    REFERENCES company_schema.lead_sources (id_lead_source)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.leads
    ADD CONSTRAINT leads_lead_statuses_fk FOREIGN KEY (id_lead_status)
    REFERENCES company_schema.lead_statuses (id_lead_status)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.lead_assignments
    ADD CONSTRAINT lead_assignments_leads_fk FOREIGN KEY (id_lead)
    REFERENCES company_schema.leads (id_lead)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.lead_assignments
    ADD CONSTRAINT lead_assignments_sales_agents_fk FOREIGN KEY (id_sales_agent)
    REFERENCES company_schema.sales_agents (id_sales_agent)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE company_schema.lead_assignments
    ADD CONSTRAINT lead_assignments_business_lines_fk FOREIGN KEY (id_business_line)
    REFERENCES company_schema.business_lines (id_business_line)
    ON DELETE CASCADE ON UPDATE CASCADE;


-- NOT NULL CONSTRAINTS

-- business_lines

ALTER TABLE company_schema.business_lines ADD CONSTRAINT business_lines_name_nn CHECK (name IS NOT NULL);
ALTER TABLE company_schema.business_lines ADD CONSTRAINT business_lines_description_nn CHECK (description IS NOT NULL);
ALTER TABLE company_schema.business_lines ADD CONSTRAINT business_lines_is_active_nn CHECK (is_active IS NOT NULL);

-- sales_agents

ALTER TABLE company_schema.sales_agents ADD CONSTRAINT sales_agents_name_nn CHECK (name IS NOT NULL);
ALTER TABLE company_schema.sales_agents ADD CONSTRAINT sales_agents_first_surname_nn CHECK (first_surname IS NOT NULL);
ALTER TABLE company_schema.sales_agents ADD CONSTRAINT sales_agents_email_nn CHECK (email IS NOT NULL);
ALTER TABLE company_schema.sales_agents ADD CONSTRAINT sales_agents_phone_nn CHECK (phone IS NOT NULL);
ALTER TABLE company_schema.sales_agents ADD CONSTRAINT sales_agents_is_active_nn CHECK (is_active IS NOT NULL);

-- sales_agents_business_lines

ALTER TABLE company_schema.sales_agents_business_lines
    ADD CONSTRAINT sales_agents_business_lines_is_active_nn CHECK (is_active IS NOT NULL);
ALTER TABLE company_schema.sales_agents_business_lines 
    ADD CONSTRAINT sales_agents_business_lines_assigned_at_nn CHECK (assigned_at IS NOT NULL);

-- leads

ALTER TABLE company_schema.leads ADD CONSTRAINT leads_name_nn CHECK (name IS NOT NULL);
ALTER TABLE company_schema.leads ADD CONSTRAINT leads_first_surname_nn CHECK (first_surname IS NOT NULL);
ALTER TABLE company_schema.leads ADD CONSTRAINT leads_email_nn CHECK (email IS NOT NULL);
ALTER TABLE company_schema.leads ADD CONSTRAINT leads_created_at_nn CHECK (created_at IS NOT NULL);
ALTER TABLE company_schema.leads ADD CONSTRAINT leads_id_lead_source_nn CHECK (id_lead_source IS NOT NULL);
ALTER TABLE company_schema.leads ADD CONSTRAINT leads_id_lead_status_nn CHECK (id_lead_status IS NOT NULL);

-- lead_sources

ALTER TABLE company_schema.lead_sources ADD CONSTRAINT lead_sources_name_nn CHECK (name IS NOT NULL);
ALTER TABLE company_schema.lead_sources ADD CONSTRAINT lead_sources_id_business_lines_nn CHECK (id_business_line IS NOT NULL);

-- lead_statuses

ALTER TABLE company_schema.lead_statuses ADD CONSTRAINT lead_statuses_name_nn CHECK (name IS NOT NULL);

-- leads assignments

ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_id_lead_nn CHECK (id_lead IS NOT NULL);
ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_id_sales_agent_nn CHECK (id_sales_agent IS NOT NULL);
ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_id_business_line_nn CHECK (id_business_line IS NOT NULL);
ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_assigned_at_nn CHECK (assigned_at IS NOT NULL);
ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_assigned_by_nn CHECK (assigned_by IS NOT NULL);
ALTER TABLE company_schema.lead_assignments ADD CONSTRAINT lead_assignments_is_active_nn CHECK (is_active IS NOT NULL);


-- UNIQUE CONSTRAINTS

-- sales_agents

ALTER TABLE company_schema.sales_agents
    ADD CONSTRAINT sales_agents_email_un UNIQUE (email);

-- leads

ALTER TABLE company_schema.leads
    ADD CONSTRAINT leads_email_un UNIQUE (email);
