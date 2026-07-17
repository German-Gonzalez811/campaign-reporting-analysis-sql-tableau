/* 
Project: Public Global Delivery - Campaign Reporting Data Set for a Disease Medicine

Description:
This script creates the database and raw tables needed to load raw_rfi_data
from DoubleClick Campaign Manager and raw_ga_data from Google Analytics.*/

-- 1. Database Setup
DROP DATABASE IF EXISTS public_global_delivery;

CREATE DATABASE public_global_delivery
CHARACTER SET utf8mb4;

USE public_global_delivery;

-- 2. Table Creation

CREATE TABLE raw_rfi_data (
    rfi_id INT AUTO_INCREMENT,
    campaign VARCHAR(255),
    report_month VARCHAR(20),
    site_directory VARCHAR(150),
    placement_dcm VARCHAR(255),
    creative VARCHAR(255),
    creative_dimensions VARCHAR(100),
    platform_type VARCHAR(100),
    impressions VARCHAR(50),
    clicks VARCHAR(50),
    PRIMARY KEY (rfi_id)
);

CREATE TABLE raw_ga_data (
    ga_id INT AUTO_INCREMENT,
    source VARCHAR(150),
    report_month VARCHAR(20),
    device_category VARCHAR(100),
    ad_content VARCHAR(255),
    sessions VARCHAR(50),
    users VARCHAR(50),
    new_users VARCHAR(50),
    pageviews VARCHAR(50),
    session_duration VARCHAR(50),
    calculated_atos VARCHAR(50),
    PRIMARY KEY (ga_id)
);

-- 3. Structure Validation
SHOW TABLES;

DESCRIBE raw_rfi_data;
DESCRIBE raw_ga_data;

-- 4. Load CSV Data
-- Note: Update the file paths below according to the local location of the CSV files.
-- CSV files are located in the data/csv folder.
LOAD DATA LOCAL INFILE '/Users/germangonzalez/Documents/Analisis de Datos/SQL/public_global_delivery/data/csv/raw_rfi_data.csv'
INTO TABLE raw_rfi_data
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    campaign,
    report_month,
    site_directory,
    placement_dcm,
    creative,
    creative_dimensions,
    platform_type,
    impressions,
    clicks
);

LOAD DATA LOCAL INFILE '/Users/germangonzalez/Documents/Analisis de Datos/SQL/public_global_delivery/data/csv/raw_ga_data.csv'
INTO TABLE raw_ga_data
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    source,
    report_month,
    device_category,
    ad_content,
    sessions,
    users,
    new_users,
    pageviews,
    session_duration,
    calculated_atos
);

-- 5. Data Load Validation
SELECT 
    'raw_rfi_data' AS table_name,
    COUNT(*) AS total_rows 
FROM raw_rfi_data

UNION ALL

SELECT 
    'raw_ga_data' AS table_name,
    COUNT(*) AS total_rows 
FROM raw_ga_data;

/* Report: raw_rfi_data contains 4,244 records, while raw_ga_data contains 2,403 records*/
