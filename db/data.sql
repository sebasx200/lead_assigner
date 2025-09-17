-- ============================================================================
-- SEED DATA FOR LEAD ASSIGNMENT SYSTEM
-- Sample data for demonstration and testing
-- ============================================================================

-- Clear existing data
DELETE FROM company_schema.leads;
DELETE FROM company_schema.sales_agents_business_lines;
DELETE FROM company_schema.lead_sources;
DELETE FROM company_schema.lead_statuses;
DELETE FROM company_schema.sales_agents;
DELETE FROM company_schema.business_lines;

-- Reset sequences
ALTER SEQUENCE company_schema.business_line_id_seq RESTART WITH 1;
ALTER SEQUENCE company_schema.lead_id_seq RESTART WITH 1;
ALTER SEQUENCE company_schema.lead_source_id_seq RESTART WITH 1;
ALTER SEQUENCE company_schema.lead_status_id_seq RESTART WITH 1;

-- ============================================================================
-- 1. BUSINESS LINES
-- ============================================================================

INSERT INTO company_schema.business_lines (name, description, is_active) VALUES
('Real Estate', 'Property sales, rentals, and real estate investments', true),
('Insurance', 'Life, auto, and property insurance products', true),
('Technology', 'Software development and IT consulting services', true),
('Finance', 'Personal loans, mortgages, and financial planning', true),
('Marketing', 'Digital marketing and advertising services', true),
('General purposes', 'Sales in general', true);

-- ============================================================================
-- 2. SALES AGENTS
-- ============================================================================

INSERT INTO company_schema.sales_agents (id_sales_agent, name, first_surname, second_surname, email, phone, is_active) VALUES
-- Real Estate specialists
('RE001', 'Carlos', 'Rodriguez', 'Martinez', 'carlos.rodriguez@company.com', '+57-300-1234567', true),
('RE002', 'Maria', 'Garcia', 'Lopez', 'maria.garcia@company.com', '+57-300-2345678', true),
('RE003', 'Luis', 'Fernandez', NULL, 'luis.fernandez@company.com', '+57-300-3456789', true),

-- Insurance specialists  
('IN001', 'Ana', 'Morales', 'Castro', 'ana.morales@company.com', '+57-300-4567890', true),
('IN002', 'Pedro', 'Silva', 'Gomez', 'pedro.silva@company.com', '+57-300-5678901', true),

-- Technology specialists
('TE001', 'Sofia', 'Jimenez', 'Ruiz', 'sofia.jimenez@company.com', '+57-300-6789012', true),
('TE002', 'Diego', 'Vargas', 'Herrera', 'diego.vargas@company.com', '+57-300-7890123', true),

-- Finance specialists
('FI001', 'Carmen', 'Ortiz', 'Mendez', 'carmen.ortiz@company.com', '+57-300-8901234', true),
('FI002', 'Ricardo', 'Torres', 'Sanchez', 'ricardo.torres@company.com', '+57-300-9012345', true),

-- Multi-skilled agents (can handle multiple business lines)
('MS001', 'Isabella', 'Cruz', 'Ramirez', 'isabella.cruz@company.com', '+57-301-1234567', true),
('MS002', 'Alejandro', 'Gutierrez', 'Vega', 'alejandro.gutierrez@company.com', '+57-301-2345678', true),

-- Inactive agent for testing
('IN999', 'Juan', 'Inactive', 'Agent', 'inactive@company.com', '+57-300-0000000', false);


-- ============================================================================
-- 3. AGENT-BUSINESS LINE RELATIONSHIPS
-- ============================================================================

INSERT INTO company_schema.sales_agents_business_lines (id_sales_agent, id_business_line, is_active) VALUES
-- Real Estate specialists
('RE001', 1, true),  -- Carlos -> Real Estate
('RE002', 1, true),  -- Maria -> Real Estate  
('RE003', 1, true),  -- Luis -> Real Estate

-- Insurance specialists
('IN001', 2, true),  -- Ana -> Insurance
('IN002', 2, true),  -- Pedro -> Insurance

-- Technology specialists
('TE001', 3, true),  -- Sofia -> Technology
('TE002', 3, true),  -- Diego -> Technology

-- Finance specialists  
('FI001', 4, true),  -- Carmen -> Finance
('FI002', 4, true),  -- Ricardo -> Finance

-- Multi-skilled agents
('MS001', 1, true),  -- Isabella -> Real Estate
('MS001', 2, true),  -- Isabella -> Insurance  
('MS002', 3, true),  -- Alejandro -> Technology
('MS002', 4, true),  -- Alejandro -> Finance
('MS002', 5, true);  -- Alejandro -> Marketing

-- ============================================================================
-- 4. LEAD STATUSES
-- ============================================================================

INSERT INTO company_schema.lead_statuses (name) VALUES
('New'),            -- 1: Recently created lead
('Contacted'),      -- 2: First contact made
('Qualified'),      -- 3: Lead meets criteria
('Proposal'),       -- 4: Proposal sent
('Negotiation'),    -- 5: In negotiation
('Closed Won'),     -- 6: Successfully converted
('Closed Lost'),    -- 7: Lost opportunity  
('On Hold');        -- 8: Temporarily paused

-- ============================================================================
-- 5. LEAD SOURCES
-- ============================================================================

INSERT INTO company_schema.lead_sources (name, id_business_line) VALUES
-- Real Estate sources
('Real Estate Website', 1),
('Property Portal', 1), 
('Real Estate Referral', 1),

-- Insurance sources  
('Insurance Website', 2),
('Insurance Ads', 2),
('Insurance Referral', 2),

-- Technology sources
('Tech Website', 3),
('LinkedIn Tech', 3),
('Tech Conference', 3),

-- Finance sources
('Finance Website', 4),
('Bank Partnership', 4),
('Financial Advisor Referral', 4),

-- Marketing sources
('Marketing Website', 5),
('Digital Marketing Ads', 5),

-- General sources (general purposes)
('General Website', 6),
('Cold Call', 6),
('Email Campaign', 6),
('Social Media', 6),
('Trade Show', 6),
('Customer Referral', 6);

-- ============================================================================
-- 6. SAMPLE LEADS (UNASSIGNED FOR TESTING)
-- ============================================================================

INSERT INTO company_schema.leads (name, first_surname, second_surname, email, phone, id_lead_source, id_lead_status, id_sales_agent) VALUES
-- Real Estate leads (unassigned)
('Andrea', 'Martinez', 'Lopez', 'andrea.martinez@email.com', '+57-310-1111111', 1, 1, NULL),
('Roberto', 'Gonzalez', NULL, 'roberto.gonzalez@email.com', '+57-310-1111112', 2, 1, NULL),
('Claudia', 'Herrera', 'Ruiz', 'claudia.herrera@email.com', '+57-310-1111113', 3, 1, NULL),
('Miguel', 'Castro', 'Moreno', 'miguel.castro@email.com', '+57-310-1111114', 1, 2, NULL),

-- Insurance leads (unassigned)
('Elena', 'Ramirez', 'Jimenez', 'elena.ramirez@email.com', '+57-310-2222221', 4, 1, NULL),
('Fernando', 'Delgado', NULL, 'fernando.delgado@email.com', '+57-310-2222222', 5, 1, NULL),
('Patricia', 'Navarro', 'Silva', 'patricia.navarro@email.com', '+57-310-2222223', 6, 2, NULL),

-- Technology leads (unassigned)  
('Natalia', 'Ospina', 'Garcia', 'natalia.ospina@email.com', '+57-310-3333331', 7, 1, NULL),
('Andres', 'Mejia', 'Torres', 'andres.mejia@email.com', '+57-310-3333332', 8, 1, NULL),
('Valentina', 'Rios', NULL, 'valentina.rios@email.com', '+57-310-3333333', 9, 2, NULL),

-- Finance leads (unassigned)
('Santiago', 'Pineda', 'Vargas', 'santiago.pineda@email.com', '+57-310-4444441', 10, 1, NULL),
('Gabriela', 'Cardenas', 'Mendoza', 'gabriela.cardenas@email.com', '+57-310-4444442', 11, 1, NULL),
('Daniel', 'Montoya', NULL, 'daniel.montoya@email.com', '+57-310-4444443', 12, 2, NULL),

-- General leads (from sources without specific business line)
('Camila', 'Suarez', 'Ortega', 'camila.suarez@email.com', '+57-310-5555551', 16, 1, NULL),
('Julian', 'Restrepo', 'Duarte', 'julian.restrepo@email.com', '+57-310-5555552', 17, 1, NULL),
('Mariana', 'Botero', NULL, 'mariana.botero@email.com', '+57-310-5555553', 18, 2, NULL),
('Sebastian', 'Henao', 'Castillo', 'sebastian.henao@email.com', '+57-310-5555554', 19, 1, NULL),

-- Marketing leads
('Daniela', 'Agudelo', 'Parra', 'daniela.agudelo@email.com', '+57-310-6666661', 13, 1, NULL),
('Carlos', 'Zapata', NULL, 'carlos.zapata@email.com', '+57-310-6666662', 14, 1, NULL);

-- ============================================================================  
-- 7. SOME PRE-ASSIGNED LEADS FOR WORKLOAD TESTING
-- ============================================================================

INSERT INTO company_schema.leads (name, first_surname, second_surname, email, phone, id_lead_source, id_lead_status, id_sales_agent) VALUES
-- Assigned to Carlos (RE001) - 3 leads
('Laura', 'Assigned1', NULL, 'laura.assigned1@email.com', '+57-320-1111111', 1, 3, 'RE001'),
('Pedro', 'Assigned2', 'Test', 'pedro.assigned2@email.com', '+57-320-1111112', 1, 4, 'RE001'), 
('Sofia', 'Assigned3', NULL, 'sofia.assigned3@email.com', '+57-320-1111113', 2, 3, 'RE001'),

-- Assigned to Maria (RE002) - 2 leads  
('Diego', 'Assigned4', 'Garcia', 'diego.assigned4@email.com', '+57-320-2222221', 1, 3, 'RE002'),
('Ana', 'Assigned5', NULL, 'ana.assigned5@email.com', '+57-320-2222222', 2, 5, 'RE002'),

-- Assigned to Ana (IN001) - 4 leads (higher workload)
('Mario', 'Assigned6', 'Lopez', 'mario.assigned6@email.com', '+57-320-3333331', 4, 3, 'IN001'),
('Carmen', 'Assigned7', NULL, 'carmen.assigned7@email.com', '+57-320-3333332', 5, 3, 'IN001'),
('Luis', 'Assigned8', 'Ruiz', 'luis.assigned8@email.com', '+57-320-3333333', 4, 4, 'IN001'),
('Elena', 'Assigned9', 'Castro', 'elena.assigned9@email.com', '+57-320-3333334', 6, 3, 'IN001'),

-- Assigned to Sofia (TE001) - 1 lead  
('Ricardo', 'Assigned10', NULL, 'ricardo.assigned10@email.com', '+57-320-4444441', 7, 3, 'TE001');

-- ============================================================================
-- 8. DATA VERIFICATION QUERIES (FOR TESTING)
-- ============================================================================

-- Show summary statistics
DO $$
BEGIN
    RAISE NOTICE 'DATA SETUP SUMMARY:';
    RAISE NOTICE '==================';
    RAISE NOTICE 'Business Lines: %', (SELECT COUNT(*) FROM company_schema.business_lines);
    RAISE NOTICE 'Sales Agents: %', (SELECT COUNT(*) FROM company_schema.sales_agents WHERE is_active = true);
    RAISE NOTICE 'Agent-Business Relationships: %', (SELECT COUNT(*) FROM company_schema.sales_agents_business_lines WHERE is_active = true);
    RAISE NOTICE 'Lead Sources: %', (SELECT COUNT(*) FROM company_schema.lead_sources);
    RAISE NOTICE 'Lead Statuses: %', (SELECT COUNT(*) FROM company_schema.lead_statuses);
    RAISE NOTICE 'Total Leads: %', (SELECT COUNT(*) FROM company_schema.leads);
    RAISE NOTICE 'Unassigned Leads: %', (SELECT COUNT(*) FROM company_schema.leads WHERE id_sales_agent IS NULL);
    RAISE NOTICE 'Assigned Leads: %', (SELECT COUNT(*) FROM company_schema.leads WHERE id_sales_agent IS NOT NULL);
END $$;

COMMIT;