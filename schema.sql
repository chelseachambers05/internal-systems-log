-- Schema for Internal Systems Log

-- ENUM types
CREATE TYPE incident_status AS ENUM ('open', 'in_progress', 'resolved');
CREATE TYPE criticality_level AS ENUM ('low', 'medium', 'high');
CREATE TYPE system_status AS ENUM ('active', 'deprecated');

-- SYSTEMS table
CREATE TABLE systems (
    system_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    owner_team TEXT NOT NULL,
    criticality criticality_level NOT NULL,
    system_state system_status NOT NULL DEFAULT 'active'
);

-- USERS table
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    full_name TEXT NOT NULL,
    department TEXT NOT NULL,
    job_title TEXT 
);

-- INCIDENTS table
CREATE TABLE incidents (
    incident_id SERIAL PRIMARY KEY,
    system_id INTEGER NOT NULL REFERENCES systems(system_id),
    opened_by INTEGER NOT NULL REFERENCES users(user_id),
    assigned_to INTEGER REFERENCES users(user_id),
    opened_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    incident_state incident_status NOT NULL DEFAULT 'open',
    severity criticality_level NOT NULL,
    summary TEXT NOT NULL
);

-- INCIDENT_UPDATES table
CREATE TABLE incident_updates (
    update_id SERIAL PRIMARY KEY,
    incident_id INTEGER NOT NULL REFERENCES incidents(incident_id) ON DELETE CASCADE,
    updated_by INTEGER NOT NULL REFERENCES users(user_id),
    update_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    note TEXT NOT NULL,
    status_after incident_status
);

-- ROOT_CAUSES table
CREATE TABLE root_causes (
    root_cause_id SERIAL PRIMARY KEY,
    incident_id INTEGER NOT NULL UNIQUE REFERENCES incidents(incident_id) ON DELETE CASCADE,
    category TEXT NOT NULL CHECK (category IN ('hardware', 'software', 'network', 'human_error', 'access', 'configuration', 'other')),
    description TEXT NOT NULL,
    preventive_measures TEXT
);