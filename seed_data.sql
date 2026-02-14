-- seed_data.sql
-- Sample data for Internal Systems Log

-- Run a TRUNCATE/RESTART before seeding
TRUNCATE TABLE root_causes, incident_updates, incidents, users, systems
RESTART IDENTITY CASCADE;

-- Systems
INSERT INTO systems (name, owner_team, criticality)
VALUES
  ('Inventory Tool', 'Operations', 'high'),
  ('Time Tracking', 'HR', 'medium'),
  ('File Share', 'IT', 'high'),
  ('CRM Platform', 'Sales', 'medium'),
  ('Email Service', 'IT', 'high'),
  ('VPN Access', 'IT', 'high'),
  ('HR Portal', 'HR', 'medium'),
  ('Payroll System', 'Finance', 'high'),
  ('Customer Support Tool', 'Support', 'medium'),
  ('Build Pipeline', 'Engineering', 'high')
ON CONFLICT (name) DO NOTHING;

-- Users
INSERT INTO users (full_name, department, job_title)
VALUES
  ('Alice Johnson', 'Operations', 'Analyst'),
  ('Brian Lee', 'IT', 'Systems Engineer'),
  ('Carla Smith', 'HR', 'HR Manager'),
  ('Daniel Kim', 'Sales', 'Sales Associate'),
  ('Erin Patel', 'IT', 'Help Desk Tech'),
  ('Frank Gomez', 'Engineering', 'DevOps Engineer'),
  ('Grace Nguyen', 'Support', 'Support Lead'),
  ('Hannah Brooks', 'Finance', 'Accountant'),
  ('Ivan Ross', 'Operations', 'Warehouse Lead'),
  ('Jenna Ortiz', 'HR', 'HR Specialist'),
  ('Kyle Bennett', 'Sales', 'Account Executive'),
  ('Liam Chen', 'Engineering', 'Software Engineer');

-- Incidents (look up based)
INSERT INTO incidents (system_id, opened_by, assigned_to, severity, summary)
VALUES
  -- Initial set
  ((SELECT system_id FROM systems WHERE name='Inventory Tool'),
   (SELECT user_id FROM users WHERE full_name='Alice Johnson'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   'high', 'Users unable to log into inventory system'),

  ((SELECT system_id FROM systems WHERE name='Time Tracking'),
   (SELECT user_id FROM users WHERE full_name='Carla Smith'),
   NULL,
   'medium', 'Time tracking app loading slowly'),

  ((SELECT system_id FROM systems WHERE name='File Share'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   'high', 'File share permissions error'),

  -- Expansion set
  ((SELECT system_id FROM systems WHERE name='Inventory Tool'),
   (SELECT user_id FROM users WHERE full_name='Ivan Ross'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   'high', 'Inventory counts not saving; users see timeout'),

  ((SELECT system_id FROM systems WHERE name='Inventory Tool'),
   (SELECT user_id FROM users WHERE full_name='Alice Johnson'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   'medium', 'Barcode scanner input not registering in inventory tool'),

  ((SELECT system_id FROM systems WHERE name='Time Tracking'),
   (SELECT user_id FROM users WHERE full_name='Carla Smith'),
   (SELECT user_id FROM users WHERE full_name='Jenna Ortiz'),
   'medium', 'Timesheets missing for multiple employees after sync'),

  ((SELECT system_id FROM systems WHERE name='Time Tracking'),
   (SELECT user_id FROM users WHERE full_name='Alice Johnson'),
   NULL,
   'low', 'Time tracking page loads but buttons are unresponsive'),

  ((SELECT system_id FROM systems WHERE name='File Share'),
   (SELECT user_id FROM users WHERE full_name='Grace Nguyen'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   'high', 'Shared drive access denied for support team'),

  ((SELECT system_id FROM systems WHERE name='File Share'),
   (SELECT user_id FROM users WHERE full_name='Hannah Brooks'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   'medium', 'File share links expiring immediately'),

  ((SELECT system_id FROM systems WHERE name='CRM Platform'),
   (SELECT user_id FROM users WHERE full_name='Daniel Kim'),
   (SELECT user_id FROM users WHERE full_name='Kyle Bennett'),
   'medium', 'CRM search returning incomplete results'),

  ((SELECT system_id FROM systems WHERE name='CRM Platform'),
   (SELECT user_id FROM users WHERE full_name='Kyle Bennett'),
   NULL,
   'low', 'CRM dashboard widgets not loading'),

  ((SELECT system_id FROM systems WHERE name='Email Service'),
   (SELECT user_id FROM users WHERE full_name='Carla Smith'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   'high', 'Outbound emails stuck in outbox for HR'),

  ((SELECT system_id FROM systems WHERE name='VPN Access'),
   (SELECT user_id FROM users WHERE full_name='Liam Chen'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   'high', 'VPN disconnects every few minutes for engineers'),

  ((SELECT system_id FROM systems WHERE name='HR Portal'),
   (SELECT user_id FROM users WHERE full_name='Jenna Ortiz'),
   NULL,
   'low', 'HR portal profile edit page throws validation error'),

  ((SELECT system_id FROM systems WHERE name='Payroll System'),
   (SELECT user_id FROM users WHERE full_name='Hannah Brooks'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   'high', 'Payroll export file generation failing'),

  ((SELECT system_id FROM systems WHERE name='Customer Support Tool'),
   (SELECT user_id FROM users WHERE full_name='Grace Nguyen'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   'medium', 'Support tool slow when opening large tickets'),

  ((SELECT system_id FROM systems WHERE name='Build Pipeline'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   (SELECT user_id FROM users WHERE full_name='Liam Chen'),
   'high', 'Build pipeline failing on dependency install step'),

  ((SELECT system_id FROM systems WHERE name='Build Pipeline'),
   (SELECT user_id FROM users WHERE full_name='Liam Chen'),
   NULL,
   'medium', 'CI tests intermittently timing out');

-- Incident_updates

-- Updates for: Users unable to log into inventory system
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Users unable to log into inventory system'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '20 minutes',
   'Investigating authentication service', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Users unable to log into inventory system'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '3 hours',
   'Reset user permissions and verified login works', 'resolved');

-- Updates for: Time tracking app loading slowly
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Time tracking app loading slowly'),
   (SELECT user_id FROM users WHERE full_name='Carla Smith'),
   NOW() + INTERVAL '1 hour 10 minutes',
   'Monitoring system performance', NULL);

-- Updates for: File share permissions error
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='File share permissions error'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '2 hours 30 minutes',
   'Identified incorrect group policy settings', 'in_progress');

-- Expansion updates (2 per incident, some end NULL)

-- 1) Inventory timeout
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Inventory counts not saving; users see timeout'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '35 minutes',
   'Reproduced timeout; checking DB connection pool limits', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Inventory counts not saving; users see timeout'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '6 hours 15 minutes',
   'Increased pool size and restarted service; saves confirmed', 'resolved');

-- 2) Barcode scanner
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Barcode scanner input not registering in inventory tool'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '45 minutes',
   'Verified scanner works outside app; likely browser permissions', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Barcode scanner input not registering in inventory tool'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '4 hours',
   'Updated kiosk browser settings; scanner input works now', 'resolved');

-- 3) Timesheets missing
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Timesheets missing for multiple employees after sync'),
   (SELECT user_id FROM users WHERE full_name='Jenna Ortiz'),
   NOW() + INTERVAL '2 hours',
   'Sync job ran but appears to have skipped records; escalating', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Timesheets missing for multiple employees after sync'),
   (SELECT user_id FROM users WHERE full_name='Jenna Ortiz'),
   NOW() + INTERVAL '1 day 3 hours',
   'Re-ran sync with corrected filter; timesheets restored', 'resolved');

-- 4) Buttons unresponsive
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Time tracking page loads but buttons are unresponsive'),
   (SELECT user_id FROM users WHERE full_name='Carla Smith'),
   NOW() + INTERVAL '30 minutes',
   'Issue appears browser-specific; gathering versions from users', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Time tracking page loads but buttons are unresponsive'),
   (SELECT user_id FROM users WHERE full_name='Carla Smith'),
   NOW() + INTERVAL '5 hours 20 minutes',
   'Workaround: clear cache; vendor ticket opened', NULL);

-- 5) Drive access denied
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Shared drive access denied for support team'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '1 hour 40 minutes',
   'Confirmed group membership missing for new hires', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Shared drive access denied for support team'),
   (SELECT user_id FROM users WHERE full_name='Brian Lee'),
   NOW() + INTERVAL '9 hours',
   'Added correct AD group; access confirmed', 'resolved');

-- 6) Links expiring
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='File share links expiring immediately'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '55 minutes',
   'Found link TTL misconfigured in settings', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='File share links expiring immediately'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '1 day 2 hours',
   'Reset TTL policy; verified new links remain valid', 'resolved');

-- 7) CRM search incomplete
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='CRM search returning incomplete results'),
   (SELECT user_id FROM users WHERE full_name='Kyle Bennett'),
   NOW() + INTERVAL '3 hours 10 minutes',
   'Noticed it happens only for older records; suspect indexing', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='CRM search returning incomplete results'),
   (SELECT user_id FROM users WHERE full_name='Kyle Bennett'),
   NOW() + INTERVAL '2 days 4 hours',
   'Rebuilt CRM search index; results complete now', 'resolved');

-- 8) CRM widgets not loading
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='CRM dashboard widgets not loading'),
   (SELECT user_id FROM users WHERE full_name='Daniel Kim'),
   NOW() + INTERVAL '1 hour 5 minutes',
   'Widgets fail on one dashboard only; capturing screenshots', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='CRM dashboard widgets not loading'),
   (SELECT user_id FROM users WHERE full_name='Daniel Kim'),
   NOW() + INTERVAL '1 day 6 hours',
   'Temporary workaround: switch dashboard layout; waiting on vendor', NULL);

-- 9) Outbound emails stuck
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Outbound emails stuck in outbox for HR'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '15 minutes',
   'Mail queue growing; checking SMTP relay health', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Outbound emails stuck in outbox for HR'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '7 hours 30 minutes',
   'Restarted relay and cleared queue backlog; delivery restored', 'resolved');

-- 10) VPN disconnects
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='VPN disconnects every few minutes for engineers'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   NOW() + INTERVAL '2 hours 15 minutes',
   'Correlated disconnects with gateway CPU spikes', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='VPN disconnects every few minutes for engineers'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   NOW() + INTERVAL '1 day 8 hours',
   'Scaled gateway instance; monitoring stability', NULL);

-- 11) HR portal validation
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='HR portal profile edit page throws validation error'),
   (SELECT user_id FROM users WHERE full_name='Jenna Ortiz'),
   NOW() + INTERVAL '50 minutes',
   'Validation error appears after recent form update', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='HR portal profile edit page throws validation error'),
   (SELECT user_id FROM users WHERE full_name='Jenna Ortiz'),
   NOW() + INTERVAL '6 hours 45 minutes',
   'Rolled back form change; profile edits working', 'resolved');

-- 12) Payroll export failing
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Payroll export file generation failing'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   NOW() + INTERVAL '4 hours 5 minutes',
   'Export fails with permissions error writing temp file', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Payroll export file generation failing'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   NOW() + INTERVAL '2 days 1 hour',
   'Fixed directory permissions; exports succeeding', 'resolved');

-- 13) Support tool slow
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Support tool slow when opening large tickets'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '1 hour 25 minutes',
   'Confirmed slowness tied to attachment loading', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Support tool slow when opening large tickets'),
   (SELECT user_id FROM users WHERE full_name='Erin Patel'),
   NOW() + INTERVAL '10 hours 10 minutes',
   'Enabled lazy-loading for attachments; performance improved', 'resolved');

-- 14) Build pipeline dependency install
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Build pipeline failing on dependency install step'),
   (SELECT user_id FROM users WHERE full_name='Liam Chen'),
   NOW() + INTERVAL '25 minutes',
   'Dependency registry rate-limiting requests', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='Build pipeline failing on dependency install step'),
   (SELECT user_id FROM users WHERE full_name='Liam Chen'),
   NOW() + INTERVAL '1 day 12 hours',
   'Added caching mirror and retries; builds now pass', 'resolved');

-- 15) CI tests timing out
INSERT INTO incident_updates (incident_id, updated_by, update_time, note, status_after)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='CI tests intermittently timing out'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   NOW() + INTERVAL '35 minutes',
   'Timeouts occur on integration test stage only', 'in_progress'),
  ((SELECT incident_id FROM incidents WHERE summary='CI tests intermittently timing out'),
   (SELECT user_id FROM users WHERE full_name='Frank Gomez'),
   NOW() + INTERVAL '1 day 4 hours',
   'Increased test timeouts temporarily; investigating root cause', NULL);

-- Root Causes
INSERT INTO root_causes (incident_id, category, description, preventive_measures)
VALUES
  ((SELECT incident_id FROM incidents WHERE summary='Users unable to log into inventory system'),
   'access', 'Permission misconfiguration during deployment', 'Add deployment checklist validation'),

  ((SELECT incident_id FROM incidents WHERE summary='Inventory counts not saving; users see timeout'),
   'software', 'Service connection pool limits too low under load', 'Load test + set baseline pool sizing'),

  ((SELECT incident_id FROM incidents WHERE summary='Shared drive access denied for support team'),
   'access', 'Incorrect AD group assignments for new hires', 'Automate group assignment via onboarding checklist'),

  ((SELECT incident_id FROM incidents WHERE summary='Outbound emails stuck in outbox for HR'),
   'network', 'SMTP relay process stalled and queue backed up', 'Add health checks + auto-restart relay'),

  ((SELECT incident_id FROM incidents WHERE summary='Payroll export file generation failing'),
   'configuration', 'Permissions misconfigured on export temp directory', 'Harden config management + permission audits'),

  ((SELECT incident_id FROM incidents WHERE summary='Build pipeline failing on dependency install step'),
   'network', 'Registry rate limiting during peak usage', 'Use dependency caching mirror'),

  ((SELECT incident_id FROM incidents WHERE summary='File share links expiring immediately'),
   'configuration', 'TTL policy set to 0 due to misapplied template', 'Change review before policy deployment'),

  ((SELECT incident_id FROM incidents WHERE summary='CRM search returning incomplete results'),
   'software', 'Search index became stale after batch import', 'Schedule index rebuild after imports');
