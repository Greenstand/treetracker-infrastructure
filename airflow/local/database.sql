-- Local (k3d) database setup for Airflow. Run by the `airflow` step of treetracker/k3s/up.sh,
-- as the `postgres` superuser, on the local `treetracker` database. Safe to run again.
--
-- Same layout as dev/prod (database-grants/terraform/*/schemas/airflow): schema `airflow` and
-- role `s_airflow`, whose search_path is that schema only. So the Airflow tables stay in their
-- own schema, away from `public` and `treetracker`. The password matches local/secrets.yaml.
SET client_min_messages = warning;

DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 's_airflow') THEN
    CREATE ROLE s_airflow LOGIN PASSWORD 'airflow';
  END IF;
END
$$;

CREATE SCHEMA IF NOT EXISTS airflow;
GRANT USAGE, CREATE ON SCHEMA airflow TO s_airflow;
ALTER ROLE s_airflow SET search_path = airflow;
