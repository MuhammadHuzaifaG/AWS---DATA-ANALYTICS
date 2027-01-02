# Global Demographics Intelligence on Amazon RDS 

## Executive Summary
Country-level SQL analytics workflow built on Amazon RDS using the `world.country` table. The work covers schema auditing, numeric and null hygiene, analytical querying. The goal is to turn a static reference table into a reliable reporting layer without over-provisioning database resources.

## Main Business Problem
Organizations evaluating regional markets, supply chains, or public-sector programs often inherit country tables that mix raw reporting states with missing values, inconsistent units, and unindexed filters. Table rows such as `ABW` and `AIA` have blank `IndepYear` values, `AFG` and `AIA` have blank `GNPOld` values, and `GovernmentForm` mixes sovereign states with territories. Relying on ad-hoc `SELECT` queries against an unvalidated RDS table leads to skewed totals, broken joins, and slow regional lookups.

## Methodology
1. Capture the source `country` snapshot into Staging
2. Separate raw ingestion from cleaned reporting views so source records remain auditable. (Schema, Key, and Encoding Audit)
3. Normalize text fields, guard division-by-zero in ratios, and flag missing or abrupt `GNP` / `GNPOld` deltas rather than silently dropping records.
4. EDA and data cleansing
5. Execute stakeholder-driven SQL queries

## Data Modeling Diagram
```text
[Amazon RDS MySQL]
  |
  +-- world.country (Raw source: Code PK, Name, Continent, Region, Metrics)
        |
        v
  +-- analytics_stage.country_clean (Trimmed keys, DECIMAL ratios, quality flags)
```

## Dataset Context, Attributes, and Source
MySQL `world` sample dataset. Official setup documentation and download listings are available at [MySQL Setting Up the world Database](https://dev.mysql.com/doc/world-setup/en/world-setup-installation.html) and [MySQL Other Downloads](https://dev.mysql.com/doc/index-other.html).

* `Code`: 3-character country identifier and primary key (e.g., `ABW`, `AFG`, `AGO`, `AIA`, `ALB`)
* `Name`: Country or territory display name
* `Continent`: Broad geographic grouping (e.g., `North America`, `Asia`, `Africa`, `Europe`)
* `Region`: Sub-regional market grouping (e.g., `Caribbean`, `Southern and Central Asia`)
* `SurfaceArea`: Land area in square kilometers
* `IndepYear`: Year of independence, nullable for dependent territories
* `Population`: Resident population count
* `LifeExpectancy`: Average life expectancy in years, nullable
* `GNP`: Gross National Product reference figure, nullable
* `GNPOld`: Prior comparison GNP figure, nullable
* `LocalName`: Native or local name string
* `GovernmentForm`: Legal or administrative classification
* `Capital`: Numeric city reference ID, nullable
* `Code2`: 2-character country code (e.g., `AW`, `AF`, `AO`, `AI`, `AL`)

## Tech Stack
* Database engine: Amazon RDS
* Querying and administration: MariaDB CLI via EC2 `Command Host` (Session Manager)
* SQL

## Connection
1. Open the AWS Console, Connect to the EC2 `Command Host` via **Session Manager**
2. Start the terminal
3. Run in terminal
   ```bash
	sudo su -
	cd /home/ec2-user/
	mysql -u root --password='password' 

   ```
   
## Stakeholder Questions and Analytics Queries

### 1. Which countries have incomplete economic baselines (`GNP` present without `GNPOld`, or vice versa) before we compare growth?
```sql
SELECT Code,
       Name,
       Continent,
       Region,
       GNP,
       GNPOld
FROM world.country
WHERE (GNP IS NULL AND GNPOld IS NOT NULL)
   OR (GNP IS NOT NULL AND GNPOld IS NULL)
ORDER BY Continent, Name;
```

### 2. How do population density and implied GNP per person compare across countries with valid population and area?
```sql
SELECT Code,
       Name,
       Continent,
       Population,
       SurfaceArea,
       ROUND(Population / NULLIF(SurfaceArea, 0), 2) AS density_per_km2,
       ROUND((GNP * 1000000.0) / NULLIF(Population, 0), 2) AS gnp_per_capita_usd
FROM world.country
WHERE Population > 0
  AND SurfaceArea > 0
ORDER BY GNP DESC;
```

### 3. Within each continent, which markets rank highest by `GNP` and what is their share of the continent's reported total?
```sql
SELECT Continent,
       Name,
       GNP,
       DENSE_RANK() OVER (PARTITION BY Continent ORDER BY GNP DESC) AS gnp_rank,
       ROUND(100.0 * GNP / NULLIF(SUM(GNP) OVER (PARTITION BY Continent), 0), 2) AS pct_continent_gnp
FROM world.country
WHERE GNP IS NOT NULL
ORDER BY Continent, gnp_rank;
```

## Final Outcomes and Results
Separating raw `world.country` records from cleaned reporting views prevents silent errors caused by missing `IndepYear` and `GNPOld` entries in the source table. Stakeholders get consistent density and per-capita proxies guarded against zero denominators, continent-level rankings via window functions, and a clear audit trail showing which rows require manual verification before executive reporting. In the sandboxed lab setup, keeping the RDS instance private inside the VPC preserves network isolation while allowing repeatable SQL exports for downstream BI tools.

## Business Recommendations
1. **Enforce a two-tier read/write contract:** Keep operational updates isolated from reporting consumers by publishing views in a dedicated schema (`analytics_mart`) and restricting analysts to read-only credentials.
2. **Preserve incomplete territories with explicit flags:** Do not delete rows like `ABW` or `AIA` when `IndepYear` or `GNPOld` is blank; tag them in a quality column so regional expansion and compliance teams understand coverage gaps.
3. **Add targeted indexes only after query-plan checks:** Index `Region` and `Population` (or `Continent` and `GNP`) only when measured filter and sort workloads justify the extra `gp3` storage and write overhead.
4. **Close sandbox gaps before production cutover:** Re-enable automated backups, point-in-time recovery, Performance Insights, and CloudWatch alarms on CPU, credit balance, and storage once the lab workflow moves to a client account.

## Repository Structure
```text
|-- README.md
|-- Dataset/
|   |-- country.xlsx
|   |-- data_dictionary.xlsx
|-- Screenshots/
|   |-- Images
|-- 01_stage_country.sql
|-- 02_clean_country.sql
|-- 03_quality_checks.sql
|-- 04_stakeholder_queries.sql
```

### Credit [@Learn Tech Global](https://www.linkedin.com/company/learntechglobal/) | [AWS re/Start Course](https://aws.amazon.com/)

## Thanks for viewing repo.
