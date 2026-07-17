/* 
Project: Public Global Delivery - Campaign Reporting Data Set for a Disease Medicine

Description:
This script creates the database and raw tables needed to load raw_rfi_data
from DoubleClick Campaign Manager and raw_ga_data from Google Analytics.*/

-- 11. Create Clean tables

DROP TABLE IF EXISTS clean_rfi_data;
DROP TABLE IF EXISTS clean_ga_data;

CREATE TABLE clean_rfi_data(
		clean_rfi_id INT AUTO_INCREMENT,
        raw_rfi_id INT,
		campaign VARCHAR(255),
		report_month DATE,
		source_site VARCHAR(150),
		placement_dcm VARCHAR(255),
		creative VARCHAR(255),
		creative_dimensions VARCHAR(100),
		device_type VARCHAR(100),
        impressions INT UNSIGNED,
        clicks INT UNSIGNED,
		rfi_record_status VARCHAR(100), -- rfi records is valid or has a tracking issue
        source_match_result VARCHAR(50), -- rfi source is different from ga.
        PRIMARY KEY (clean_rfi_id));

CREATE TABLE clean_ga_data(
		clean_ga_id INT AUTO_INCREMENT,
        raw_ga_id INT,
        source_site VARCHAR (150),
        report_month DATE,
        device_type VARCHAR(100),
        ad_content VARCHAR (255),
        sessions INT UNSIGNED,
        users INT UNSIGNED,
        new_users INT UNSIGNED,
        pageviews INT UNSIGNED,
        session_duration INT UNSIGNED,
        ga_quality_status VARCHAR(100), -- ga records is valid or has a tracking issue
        PRIMARY KEY (clean_ga_id));

-- 11.1 Check zero activity records
SELECT
	'raw_rfi_data' AS table_name,
	COUNT(*) AS total_rows,
    SUM(CASE
			WHEN CAST(impressions AS UNSIGNED)= 0
				AND CAST(clicks AS UNSIGNED)= 0
			THEN 1 ELSE 0
		END) AS zero_activity_rows,
        ROUND(SUM(
					CASE
						WHEN CAST(impressions AS UNSIGNED)= 0
							AND CAST(clicks AS UNSIGNED)=0
						THEN 1 ELSE 0
					END) * 100/ COUNT(*),2) AS zero_activity_percentage
FROM raw_rfi_data;

/* Report: Records with impressions=0 and clicks=0 are considered Zero activity records.
They are kept in the raw table but excluded from the clean analytical table because they do not
contribute. */

-- 11.2 cleaning rfi

DROP VIEW IF EXISTS final_clean_rfi_data;
 
CREATE VIEW final_clean_rfi_data AS

SELECT
	rfi_id AS raw_rfi_id,
    TRIM(campaign) AS campaign,
    CAST(CONCAT(TRIM(report_month),'-01') AS DATE) AS report_month,

	CASE 
		WHEN site_directory IS NULL OR TRIM(site_directory)='' OR TRIM(site_directory)= '(not set)' 
			THEN 'Unknown'
		ELSE TRIM(site_directory)  
	END AS source_site,
    
    CASE 
		WHEN placement_dcm IS NULL OR TRIM(placement_dcm)='' OR TRIM(placement_dcm)= '(not set)' 
			THEN 'Unknown'
		ELSE TRIM(placement_dcm)
	END AS placement_dcm,
    
    CASE 
		WHEN creative IS NULL OR TRIM(creative)='' OR TRIM(creative)= '(not set)' 
			THEN 'Unknown'
		ELSE TRIM(creative)
	END AS creative,
    
    CASE 
		WHEN creative_dimensions IS NULL OR TRIM(creative_dimensions)='' OR TRIM(creative_dimensions)= '(not set)' 
			THEN 'Unknown'
		ELSE TRIM(creative_dimensions)
	END AS creative_dimensions,
    
    CASE
		WHEN platform_type IS NULL OR TRIM(platform_type)= '' OR TRIM(platform_type)= '(not set)'
			THEN 'Unknown'
		WHEN TRIM(platform_type) IN('Smartphone', 'Mobile midrange: feature phone')
			THEN 'Mobile'
		ELSE TRIM(platform_type)
	END AS device_type,
    
    CAST(impressions AS UNSIGNED) AS impressions,
    CAST(clicks AS UNSIGNED) AS clicks,

	CASE
		WHEN CAST(impressions AS UNSIGNED)=0
			AND CAST(clicks AS UNSIGNED) >0
            THEN 'Clicks without impressions'
		ELSE 'Valid'
	END AS rfi_record_status,
    
    CASE
		WHEN EXISTS(
			SELECT 1
			FROM raw_ga_data g
			WHERE TRIM(g.source) = TRIM(site_directory)) THEN 'Matched with ga'
		ELSE 'rfi only'
	END AS source_match_result
    
FROM raw_rfi_data

WHERE NOT(
	CAST(impressions AS UNSIGNED)=0
    AND CAST(clicks AS UNSIGNED)=0);
    
-- 11.3 Load clean rfi table

TRUNCATE TABLE clean_rfi_data;

INSERT INTO clean_rfi_data (
    raw_rfi_id,
    campaign,
    report_month,
    source_site,
    placement_dcm,
    creative,
    creative_dimensions,
    device_type,
    impressions,
    clicks,
    rfi_record_status,
    source_match_result)
	SELECT
		MIN(raw_rfi_id) AS raw_rfi_id,
		campaign,
		report_month,
		source_site,
		placement_dcm,
		creative,
		creative_dimensions,
		device_type,
		impressions,
		clicks,
		rfi_record_status,
		source_match_result
	FROM final_clean_rfi_data
GROUP BY
    campaign,
    report_month,
    source_site,
    placement_dcm,
    creative,
    creative_dimensions,
    device_type,
    impressions,
    clicks,
    rfi_record_status,
    source_match_result;
    
-- 12.1 Check zero activity records
SELECT
	'raw_ga_data' AS table_name,
	COUNT(*) AS total_rows,
    SUM(CASE
			WHEN CAST(sessions AS UNSIGNED)= 0
				AND CAST(users AS UNSIGNED)= 0
                AND CAST(pageviews AS UNSIGNED)=0
			THEN 1 ELSE 0
		END) AS zero_activity_rows,
        ROUND(SUM(
					CASE
						WHEN CAST(sessions AS UNSIGNED)= 0
							AND CAST(users AS UNSIGNED)= 0
							AND CAST(pageviews AS UNSIGNED)=0
						THEN 1 ELSE 0
					END) * 100/ COUNT(*),2) AS zero_activity_percentage
FROM raw_ga_data;

/* Report: No zero activity records were found in raw_ga_data. therefore, all ga will be included
in the clean analytical table*/

-- 12.2 Cleaning ga

DROP VIEW IF EXISTS final_clean_ga_data;

CREATE VIEW final_clean_ga_data AS
SELECT
	ga_id AS raw_ga_id,
    
    CASE 
		WHEN source IS NULL OR TRIM(source)='' OR TRIM(source)= '(not set)' 
			THEN 'Unknown'
		ELSE TRIM(source)
	END AS source_site,
    
    CAST(CONCAT(TRIM(report_month), '-01') AS DATE) AS report_month,
    
    CASE
        WHEN device_category IS NULL OR TRIM(device_category) = '' OR TRIM(device_category) = '(not set)'
            THEN 'Unknown'
        WHEN LOWER(TRIM(device_category)) = 'mobile'
            THEN 'Mobile'
        WHEN LOWER(TRIM(device_category)) = 'desktop'
            THEN 'Desktop'
        WHEN LOWER(TRIM(device_category)) = 'tablet'
            THEN 'Tablet'
        WHEN LOWER(TRIM(device_category)) = 'cross device'
            THEN 'Cross Device'
        ELSE TRIM(device_category)
    END AS device_type,
    
    CASE
        WHEN ad_content IS NULL OR TRIM(ad_content) = '' OR TRIM(ad_content) = '(not set)'
            THEN 'Unknown'
        ELSE TRIM(ad_content)
    END AS ad_content,
		
	CAST(sessions AS UNSIGNED) AS sessions,
    CAST(users AS UNSIGNED) AS users,
    CAST(new_users AS UNSIGNED) AS new_users,
    CAST(pageviews AS UNSIGNED) AS pageviews,
    CAST(session_duration AS UNSIGNED) AS session_duration,
    
    CASE
        WHEN CAST(new_users AS UNSIGNED) > CAST(users AS UNSIGNED)
          OR CAST(pageviews AS UNSIGNED) < CAST(sessions AS UNSIGNED)
            THEN 'Consistency issue'
        ELSE 'Valid'
    END AS ga_quality_status

FROM raw_ga_data;

-- 12.3 Load clean ga table
TRUNCATE TABLE clean_ga_data;

INSERT INTO clean_ga_data (
    raw_ga_id,
    source_site,
    report_month,
    device_type,
    ad_content,
    sessions,
    users,
    new_users,
    pageviews,
    session_duration,
    ga_quality_status)
SELECT
    MIN(raw_ga_id) AS raw_ga_id,
    source_site,
    report_month,
    device_type,
    ad_content,
    sessions,
    users,
    new_users,
    pageviews,
    session_duration,
    ga_quality_status
FROM final_clean_ga_data
GROUP BY
    source_site,
    report_month,
    device_type,
    ad_content,
    sessions,
    users,
    new_users,
    pageviews,
    session_duration,
    ga_quality_status;
    
-- 13 Data Load Validation
SELECT 
    'clean_rfi_data' AS table_name,
    COUNT(*) AS total_rows 
FROM clean_rfi_data

UNION ALL

SELECT 
    'clean_ga_data' AS table_name,
    COUNT(*) AS total_rows 
FROM clean_ga_data;

/* Report: raw_rfi_data contains 4,244 records, while raw_ga_data contains 2,403 records*/

-- 14. Validate statys fields

SELECT
	'clean_rfi_data' AS table_name,
	rfi_record_status,
    source_match_result,
    COUNT(*) AS total_rows
FROM clean_rfi_data
GROUP BY rfi_record_status,
		source_match_result;

SELECT
	'clean_ga_data' AS table_name,
    ga_quality_status,
    COUNT(*) AS total_rows
FROM clean_ga_data
GROUP BY ga_quality_status;

/* Report: Clean tables were created from the raw dataset. rfi records with no delivery activity were excluded from
the clean table, while ga records were fully included. Text fields were standardized, date fields were converted,
numeric metrics were cast into integer fields.*/