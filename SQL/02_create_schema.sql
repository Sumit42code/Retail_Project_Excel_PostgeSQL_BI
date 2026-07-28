/*
Project: Retail Sales and Inventory Analytics
File: 03_verify_schema.sql
Purpose: Confirm that the database schema was created correctly
*/
--Learned about it during making of this project
CREATE SCHEMA IF NOT EXISTS retail;

COMMENT ON SCHEMA retail IS
'Schema containing the tables for the Retail Sales and Inventory Analytics project';

SELECT current_database();