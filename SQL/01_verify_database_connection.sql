/* Project: Retail Sales and Inventory Analytics File.
01_verify_database_connection.sql
Purpose: verify if the databse connection is exsist*/

SELECT current_database();

SELECT
    current_database() AS connected_database,
    current_user AS connected_user,
    version() AS postgresql_version;
