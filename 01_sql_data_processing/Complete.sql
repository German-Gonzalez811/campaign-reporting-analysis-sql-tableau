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

-- 6. Month Range Validation-
SELECT
	'raw_rfi_data' AS table_name,
    report_month,
    COUNT(*) AS total_rows
FROM raw_rfi_data
GROUP BY report_month

UNION ALL

SELECT
	'raw_ga_data' AS table_name,
    report_month,
    COUNT(*) AS total_rows
FROM raw_ga_data
GROUP BY report_month

ORDER BY table_name, report_month;

/* Report: raw_rfi_data contains records from 2021-01 to 2021-10, while raw-ga_data contains
records from 2021-04 to 2021-10. Therefore, the comparable analysis between both sources
should focus on the shared period from 2021-04 to 2021-10 

This helps explain why raw_rfi_data has more records than raw_ga_datam as show in the row count
validation (point6)*/

-- 7. Check missing or not set values
SELECT
	'raw_rfi_data' AS table_name,
    SUM(CASE WHEN campaign IS NULL OR TRIM(campaign)='' OR campaign= '(not set)' THEN 1 ELSE 0 END) AS campaign_issues,
    SUM(CASE WHEN report_month IS NULL OR TRIM(report_month)='' OR report_month= '(not set)' THEN 1 ELSE 0 END) AS report_month_issues,
    SUM(CASE WHEN site_directory IS NULL OR TRIM(site_directory)='' OR site_directory= '(not set)' THEN 1 ELSE 0 END) AS site_directory_issues,
    SUM(CASE WHEN placement_dcm IS NULL OR TRIM(placement_dcm)='' OR placement_dcm= '(not set)' THEN 1 ELSE 0 END) AS placement_dcm_issues,
    SUM(CASE WHEN creative IS NULL OR TRIM(creative)='' OR creative= '(not set)' THEN 1 ELSE 0 END) AS creative_issues,
    SUM(CASE WHEN creative_dimensions IS NULL OR TRIM(creative_dimensions)='' OR creative_dimensions= '(not set)' THEN 1 ELSE 0 END) AS creative_dimensions_issues,
    SUM(CASE WHEN platform_type IS NULL OR TRIM(platform_type)='' OR platform_type= '(not set)' THEN 1 ELSE 0 END) AS platform_type_issues
FROM raw_rfi_data;

SELECT
	'raw_ga_data' AS table_name,
    SUM(CASE WHEN source IS NULL OR TRIM(source)='' OR source= '(not set)' THEN 1 ELSE 0 END) AS source_issues,
    SUM(CASE WHEN report_month IS NULL OR TRIM(report_month)='' OR report_month= '(not set)' THEN 1 ELSE 0 END) AS report_month_issues,
    SUM(CASE WHEN device_category IS NULL OR TRIM(device_category)='' OR device_category= '(not set)' THEN 1 ELSE 0 END) AS device_category_issues,
    SUM(CASE WHEN ad_content IS NULL OR TRIM(ad_content)='' OR ad_content= '(not set)' THEN 1 ELSE 0 END) AS ad_content_issues
FROM raw_ga_data;

/* Report: Most dimensional data quality issues in raw_rfi_data are concentrated in creative (423 issues), 
creative_dimensions (319 issues),and platform_type (895 issues). 
In raw_ga_data, the main dimensional issue is reated to device_category (180 issues).*/

-- 8. Check key numeric issues
SELECT
	'raw_rfi_data' AS table_name,
    SUM(CASE WHEN impressions IS NULL OR TRIM(impressions)='' THEN 1 ELSE 0 END) AS missing_impressions,
    SUM(CASE WHEN clicks IS NULL OR TRIM(clicks)='' THEN 1 ELSE 0 END) AS missing_clicks,
    
    SUM(CASE WHEN CAST(impressions AS UNSIGNED)= 0 THEN 1 ELSE 0 END) AS zero_impressions,
    SUM(CASE WHEN CAST(clicks AS UNSIGNED)= 0 THEN 1 ELSE 0 END) AS zero_clicks,
    
    SUM(CASE WHEN CAST(impressions AS UNSIGNED) = 0 AND CAST(clicks AS UNSIGNED) > 0 THEN 1 ELSE 0 END) AS clicks_without_impressions,
    SUM(CASE WHEN CAST(clicks AS UNSIGNED) > CAST(impressions AS UNSIGNED) THEN 1 ELSE 0 END) AS clicks_greater_than_impressions
FROM raw_rfi_data;

SELECT
	'raw_ga_data' AS table_name,
    SUM(CASE WHEN sessions IS NULL OR TRIM(sessions)='' THEN 1 ELSE 0 END) AS missing_sessions,
    SUM(CASE WHEN users IS NULL OR TRIM(users)='' THEN 1 ELSE 0 END) AS missing_users,
    SUM(CASE WHEN new_users IS NULL OR TRIM(new_users)='' THEN 1 ELSE 0 END) AS missing_new_users,
    SUM(CASE WHEN pageviews IS NULL OR TRIM(pageviews)='' THEN 1 ELSE 0 END) AS missing_pageviews,
    SUM(CASE WHEN session_duration IS NULL OR TRIM(session_duration)='' THEN 1 ELSE 0 END) AS missing_session_duration,
    SUM(CASE WHEN calculated_atos IS NULL OR TRIM(calculated_atos) = '' THEN 1 ELSE 0 END) AS missing_calculated_atos,
    
    SUM(CASE WHEN CAST(sessions AS UNSIGNED) = 0 THEN 1 ELSE 0 END) AS zero_sessions,
    SUM(CASE WHEN CAST(users AS UNSIGNED) = 0 THEN 1 ELSE 0 END) AS zero_users,
    SUM(CASE WHEN CAST(pageviews AS UNSIGNED) = 0 THEN 1 ELSE 0 END) AS zero_pageviews,
    
    SUM(CASE WHEN CAST(new_users AS UNSIGNED) > CAST(users AS UNSIGNED) THEN 1 ELSE 0 END) AS new_users_greater_than_users,
    SUM(CASE WHEN CAST(pageviews AS UNSIGNED) < CAST(sessions AS UNSIGNED) THEN 1 ELSE 0 END) AS pageviews_lower_than_sessions
 FROM raw_ga_data;
    
/* Report: The data shows that raw_rfi_data do not show missin values, but some records have
clicks without impressions (64), which may indicate tracking or data collection issues.

On the other hand, raw_ga_data are mostly complete, but some records should be reviewed because
new_users can be greater than users and pageviews can be lower than sessions.
*/

-- 9. Check possible duplicates
SELECT
	'raw_rfi_data' AS table_name,
    COUNT(*) AS possible_duplicate_groups
FROM(
	SELECT
		campaign,
        report_month,
        site_directory,
        placement_dcm,
        creative,
        creative_dimensions,
        platform_type,
        impressions,
        clicks,
        COUNT(*) AS total_repeated
	FROM raw_rfi_data
    GROUP BY
		campaign,
        report_month,
        site_directory,
        placement_dcm,
        creative,
        creative_dimensions,
        platform_type,
        impressions,
        clicks
        HAVING COUNT(*)>1
) AS duplicated_rows;

SELECT
	'raw_ga_data' AS table_name,
    COUNT(*) AS possible_duplicate_groups
FROM(
	SELECT
		source,
        report_month,
        device_category,
        ad_content,
        sessions,
        users,
        new_users,
        pageviews,
        session_duration,
        calculated_atos,
        COUNT(*) AS total_repeaed
	FROM raw_ga_data
    GROUP BY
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
        HAVING COUNT(*)>1
) AS duplicated_rows;

/* Report: The duplicate check found 89 possible duplicate groups in raw_rfi_data and no exact duplicate
group in raw_ga_data.*/

-- 10. Comparability between rfi and ga sources
SELECT DISTINCT
	r.site_directory AS rfi_site_directory,
    g.source AS ga_source
FROM raw_rfi_data r
LEFT JOIN raw_ga_data g
	ON TRIM(r.site_directory) = TRIM(g.source)
ORDER BY r.site_directory;

/* Report: Most raw_rfi_site_directory values match raw_ga_source. however, MyHeathTeams,Inc and Skin Disease New Today are
present in raw_rfi_data but not found in raw_ga_data */

-- 10.1 Impact of rfi source not found in ga
SELECT
	r.site_directory,
    COUNT(*) AS total_rows,
    SUM(CAST(r.impressions AS UNSIGNED)) AS total_impressions,
    SUM(CAST(r.clicks AS UNSIGNED)) AS total_clicks
FROM raw_rfi_data r
WHERE NOT EXISTS (
			SELECT 1
            FROM raw_ga_data g
            WHERE TRIM(r.site_directory) = TRIM(g.source))
GROUP BY r.site_directory
ORDER BY total_impressions DESC;

/* Skin Disease has a meaningul delivery impact (118 rows, 761,888 impressions, 2602 clicks), 
while MyHeathTeams, Inc has a lower impact (24 rows, 1,712 impressions, 9 clicks).*/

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

-- 15. KPIs

-- 15.1 KPIs rfi

DROP VIEW IF EXISTS kpi_rfi_summary;

CREATE VIEW kpi_rfi_summary AS
SELECT
	report_month,
    source_site,
    device_type,
    rfi_record_status,
    source_match_result,
    -- Total impressions delivered by the campaign
    SUM(impressions) AS total_impressions,
    -- Total clicks generated by the campaign
    SUM(clicks) AS total_clicks,
    -- Click-through rate by month, source, device, and status
    -- (% de personas que hicieron clic luego de que el anuncion fue mostrado)
    ROUND(SUM(clicks)*100/NULLIF(SUM(impressions),0),2) AS ctr_percentage

from clean_rfi_data

GROUP BY
	report_month,
    source_site,
    device_type,
    rfi_record_status,
    source_match_result;
    
SELECT *
FROM kpi_rfi_summary
ORDER BY ctr_percentage DESC
LIMIT 20;

-- 15.2 KPIs ga

DROP VIEW IF EXISTS kpi_ga_summary;

CREATE VIEW kpi_ga_summary AS
SELECT
	report_month,
    source_site,
    device_type,
    ga_quality_status,
    
    -- Total sessions generated on the website
    SUM(sessions) AS total_sessions,
    
    -- Total users generated on the website
    SUM(users) AS total_users,
    
    -- Total new users generated on the website
    SUM(new_users) AS total_new_users,
    
    -- Total pageviews generated on the website
	SUM(pageviews) AS total_pageviews,
    
    -- Total session duration in seconds
    SUM(session_duration) AS total_session_duration,
    
    -- Average time on site in seconds
	ROUND(SUM(session_duration) / NULLIF(SUM(sessions),0),2) AS avg_time_on_site_seconds,
    
    -- Average time on site in minutes
    ROUND((SUM(session_duration) / NULLIF(SUM(sessions), 0)) / 60,2) AS avg_time_on_site_minutes

FROM clean_ga_data

GROUP BY
		report_month,
        source_site,
        device_type,
        ga_quality_status;

SELECT *
FROM kpi_ga_summary
ORDER BY avg_time_on_site_minutes DESC
LIMIT 20;

    