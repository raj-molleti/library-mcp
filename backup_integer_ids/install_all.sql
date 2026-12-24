-- =====================================================================
-- library  |  install_all.sql
-- One-shot installer. Run from THIS folder with the mysql client:
--     mysql -u root -p < install_all.sql
-- (WARNING: 01_schema.sql drops and recreates all tables.)
-- Remove / comment the 05_seed_data line for a production install.
-- =====================================================================
source 01_schema.sql
source 02_triggers.sql
source 03_procedures.sql
source 04_views_analytics.sql
source 05_seed_data.sql
-- source 07_security_roles.sql
