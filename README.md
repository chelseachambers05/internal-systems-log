# Internal Systems Log - Database Design

## Overview
This project is a relational database designed to track incidents across internal systems. The schema focuses on enforcing data integrity through foreign keys and enums, while also supporting time-based analysis like average time to resolution.

## Tech
- PostgreSQL
- SQL

## Tables
- **systems**: internal systems/applications  
  - `name` is unique
  - `criticality` uses an enum (`low`, `medium`, `high`)
  - `system_state` uses an enum (`active`, `deprecated`)

- **users**: people who open/own/update incidents  
  - stores `full_name`, `department`, `job_title`

- **incidents**: an issue tied to a system  
  - links to `systems` (`system_id`)
  - links to `users` for `opened_by` and optional `assigned_to`
  - `incident_state` uses an enum (`open`, `in_progress`, `resolved`)
  - `severity` uses the same enum values as criticality (`low`, `medium`, `high`)
  - `opened_at` defaults to the current timestamp

- **incident_updates**: timeline/activity log for an incident  
  - each update must reference a valid incident and user (`incident_id`, `updated_by`)
  - `update_time` defaults to the current timestamp (seed data varies timestamps for time-based queries)
  - `status_after` is optional (can be NULL)

- **root_causes**: optional one-to-one root cause record per incident  
  - at most one root cause per incident (`incident_id` is UNIQUE)
  - `category` is restricted to:
    `hardware`, `software`, `network`, `human_error`, `access`, `configuration`, `other`

## Relationships
- One system → many incidents  
- One incident → many updates  
- One incident → at most one root cause  
- Users can open incidents, be assigned incidents, and create updates
- Deleting an incident cascades to its updates and root cause.

ER diagram: `er_diagram.png`

## Files
- `schema.sql` – schema + enums + constraints
- `seed_data.sql` – sample data for testing queries
- `reset.sql` – truncates tables and resets identities
- `queries.sql` – reporting/analysis queries
- `er_diagram.png` – ER diagram export
- `design_doc.pdf` – design + assumptions

## How to Run

This project was tested using PostgreSQL with pgAdmin.

1. Create a new database in pgAdmin.
2. Open the Query Tool for that database.
3. Run the contents of `schema.sql`.
4. Run the contents of `seed_data.sql`.
5. Run the contents of `queries.sql` to execute reporting queries.

## Reset and Reseed

To clear all data and reload the sample dataset:

1. Open the Query Tool.
2. Run the contents of `reset.sql`.
3. Run the contents of `seed_data.sql`.





