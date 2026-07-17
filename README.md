# Campaign Reporting Analysis- Skin Disease Medicine

## 1. Project Overview
This project analyzed a digital campaign reporting dataset for a skin disease. The analysis was developed using 2 main data sources: RFI/DCM data and Google Analytics data.

The RFI/DCM dataset was used to evaluate media delivery performance through metrics such as impressions, clicks, campaign sources, creatives, and device information.

The Google Analytics dataset was used to evaluate website behavior through metrics such as sessions, users, new users, page views, sessions duration, and average time on site.

The main goal was to clean, harmonize, consolidate, and analyze both datasets in order to build meaningful KPIs and present the results through an interactive dashboard.


## 2. Objective
The objective of this analysis was to understand the performance of a digital campaign by answering the following questions:

1. How was the campaign delivered across sources, devices, and months?
2. Which sources generated the highest volume of clicks and website sessions?
3. Which devices showed stronger click efficiency or website traffic volume?
4. What insights can be drawn from media delivery and website behavior data?
5. What recommendations could help a marketer optimize future campaign performance?

## 3. Data Sources
### RFI/DCM Data
This dataset represents media delivery performance. It includes campaign delivery information such as:

- Campaign
- Report month
- Site directory / source
- Placement
- Creative
- Creative dimensions
- Platform type
- Impressions
- Clicks

Source used to evaluate campaign exposure and ad interaction.

### Google Analytics Data
This dataset represents website behavior. It includes user activity information such as:

- Source
- Report month
- Device category
- Ad content
- Sessions
- Users
- New users
- Pageviews
- Session duration
- Average time on site

Source used to evaluate website traffic, user acquisition, and engagement.

## 4. Tools Used
The following tools were used in this project:
- **Excel**: Initial data exploration, review of formats, filters, and basic validation.
- **MySQL**: Data ingestion, raw data storage, cleaning, validation, transformation, and KPI creation.
- **Tableau**: Dashboard development and data visualization.
- **SQL**: Data quality checks, cleaning logic, aggregation, KPI calculations, and creation of reporting views.


## 5. Project Workflow
The project followed a structured data analysis workflow:
1. Data Understanding
2. Source identification
3. Raw data loading into MySQL
4. Data quality validation
5. Data cleaning and standardization
6. Data harmonization between sources
7. Creation of clean analytical tables
8. KPI construction
9. Tableau dashboard development
10. Insight generation and marketing recommendations

## 6. ETL and Data Warehouse Approach
### Extract

The original RFI/DCM and Google Analytics files were identified as the source systems. These files were reviewed to understand their structure, available fields, and analytical purpose.

### Load

The data was loaded into MySQL using raw tables. The raw layer preserved the original data without modifying it, allowing traceability between the original files and the final analytical outputs.

### Transform

The transformation process included:

- Cleaning missing or blank values
- Standardizing “not set” values as `Unknown`
- Converting date fields into proper date formats
- Casting numeric fields into integer fields
- Standardizing device categories
- Reviewing duplicate records
- Checking numeric inconsistencies
- Harmonizing sources between RFI/DCM and Google Analytics
- Creating quality status fields

### Analytical Layer

After cleaning and transformation, clean analytical tables were created. These tables were used to build KPI summary views for Tableau.

## 7. Database Structure
The SQL process created two main raw tables and two clean analytical tables.

### Raw Tables

- raw_rfi_data
- raw_ga_data

These tables stored the original imported data.

### Clean Tables

- clean_rfi_data
- `lean_ga_data

These tables stored the cleaned and standardized information used for analysis.

### KPI Views

- kpi_rfi_summary
- kpi_ga_summary

These views were created to support Tableau reporting.


## 8. Data Cleaning and Harmonization
Several data quality checks were performed before building the final KPIs.

### Main cleaning actions

- Preserved raw data in original form
- Identified missing, blank, and “not set” values
- Standardized missing text values as `Unknown`
- Converted report month into a date field
- Converted numeric metrics from text into integer fields
- Standardized device categories
- Checked zero-activity records
- Checked duplicate records
- Reviewed consistency issues in Google Analytics data
- Compared source names between RFI/DCM and GA

### Data quality examples

Some examples of data quality issues found during the process included:

- Missing or “not set” values in creative, creative dimensions, and platform type
- Undefined device categories in Google Analytics
- RFI/DCM records with clicks but zero impressions
- Google Analytics records where new users were greater than users
- Google Analytics records where pageviews were lower than sessions
- Source names available in RFI/DCM but not found in Google Analytics

## 9. Dashboard
The final dashboard was created in Tableau to present the main campaign performance results.

The dashboard includes:

- KPI cards
- Top sources by clicks
- CTR by device type
- Monthly impressions trend
- Top sources by website sessions
- Sessions by device type
- Average time on site by source
- Business insights and recommendations

## 10. Key Results

The main results from the analysis were:

- The campaign generated **113.1M impressions**.
- The campaign generated **295.6K clicks**.
- The overall CTR was **0.26%**.
- The campaign generated **135.8K sessions**.
- The campaign reached **111.1K users**.
- The campaign generated **108.5K new users**.
- The campaign generated **169.9K pageviews**.
- The average time on site was **23.7 seconds**.

## 11. Marketing Recommendations
Based on the analysis, the following recommendations were proposed:

1. Maintain Facebook as a key traffic-driving source.
2. Validate cost and conversion data before increasing investment.
3. Optimize the mobile landing page experience.
4. Review why Desktop generated the strongest CTR.
5. Apply learnings from Desktop performance to other devices.
6. Analyze engagement by source to identify higher-quality traffic.
7. Request additional cost, budget, and conversion data to evaluate business impact.

## 12. Conclusion

The analysis showed that the campaign achieved high media exposure and generated a significant amount of website traffic.

Facebook was the strongest source in terms of volume, leading both clicks and website sessions. This suggests that Facebook was the main traffic-driving source for the campaign.

Desktop showed the best CTR, which suggests stronger click efficiency compared with other device categories. However, Mobile generated the majority of website sessions, which means that the mobile experience should be considered a priority.

The analysis also showed that high volume and engagement are not always the same. Some sources may generate more traffic, while others may generate users who spend more time on the website.

## 13. SQL Concepts Applied
This project applies several SQL concepts, including:

CREATE DATABASE
CREATE TABLE
LOAD DATA LOCAL INFILE
SELECT
CASE WHEN
CAST
TRIM
GROUP BY
HAVING
LEFT JOIN
EXISTS
NOT EXISTS
UNION ALL
CREATE VIEW
DROP VIEW
TRUNCATE TABLE
Aggregations using SUM() and COUNT()


