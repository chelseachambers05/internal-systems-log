-- Sample data for testing

-- Systems
INSERT INTO systems (name, owner_team, criticality)
VALUES 
('Inventory Tool', 'Operations', 'high'),
('Time Tracking', 'HR', 'medium'),
('File Share', 'IT', 'high'),
('CRM Platform', 'Sales', 'medium');

-- Users
INSERT INTO users (full_name, department, job_title)
VALUES
('Alice Johnson', 'Operations', 'Analyst'),
('Brian Lee', 'IT', 'Systems Engineer'),
('Carla Smith', 'HR', 'HR Manager'),
('Daniel Kim', 'Sales', 'Sales Associate');

-- Incidents
INSERT INTO incidents (system_id, opened_by, assigned_to, severity, summary)
VALUES
(1, 1, 2, 'high', 'Users unable to log into inventory system'),
(2, 3, NULL, 'medium', 'Time tracking app loading slowly'),
(3, 2, 2, 'high', 'File share permissions error');

-- Incident_updates
INSERT INTO incident_updates (incident_id, updated_by, note, status_after)
VALUES
(1, 2, 'Investigating authentication service', 'in_progress'),
(1, 2, 'Reset user permissions and verified login works', 'resolved'),
(2, 3, 'Monitoring system performance', NULL),
(3, 2, 'Identified incorrect group policy settings', 'in_progress');

-- Root_causes
INSERT INTO root_causes (incident_id, category, description, preventive_measures)
VALUES
(1, 'access', 'Permission misconfiguration during deployment', 'Add deployment checklist validation');
