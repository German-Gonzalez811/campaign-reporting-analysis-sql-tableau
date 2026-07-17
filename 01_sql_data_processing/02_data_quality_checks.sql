/* 
Project: Public Global Delivery - Campaign Reporting Data Set for a Disease Medicine

Description:
This script creates the database and raw tables needed to load raw_rfi_data
from DoubleClick Campaign Manager and raw_ga_data from Google Analytics.*/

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