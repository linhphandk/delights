-- Runs once, when the Postgres data directory is first initialised.
-- Keycloak keeps its own database next to the kit database.
SELECT 'CREATE DATABASE keycloak'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'keycloak')\gexec
