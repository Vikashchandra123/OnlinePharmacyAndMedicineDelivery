-- Create databases for each service
CREATE DATABASE IF NOT EXISTS pharmacy_auth_db;
CREATE DATABASE IF NOT EXISTS pharmacy_catalog_db;
CREATE DATABASE IF NOT EXISTS pharmacy_order_db;
CREATE DATABASE IF NOT EXISTS pharmacy_admin_db;

-- Create user for each service
CREATE USER IF NOT EXISTS 'pharmacy'@'%' IDENTIFIED BY 'pharmacy';
GRANT ALL PRIVILEGES ON pharmacy_auth_db.* TO 'pharmacy'@'%';
GRANT ALL PRIVILEGES ON pharmacy_catalog_db.* TO 'pharmacy'@'%';
GRANT ALL PRIVILEGES ON pharmacy_order_db.* TO 'pharmacy'@'%';
GRANT ALL PRIVILEGES ON pharmacy_admin_db.* TO 'pharmacy'@'%';
FLUSH PRIVILEGES;