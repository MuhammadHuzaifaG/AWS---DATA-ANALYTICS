-- sudo su -
-- cd /home/ec2-user/
-- mysql -u root --password='password' 

SHOW DATABASES;
select * from country.world limit 5;

-- Capture Baseline Inventory
SELECT @@hostname AS host_name;
select @@version as engine_ver;
select @@time_zone as session_tz;

select 
	table_schema, table_name, engine, table_rows, data_length 
from information_schema.tables 
where table_schema not in('information_schema', 'mysql') 
limit 5;

-- STAGE & DATABASE
CREATE DATABASE IF NOT EXISTS ANALYTICS_STAGE 
	CHARACTER SET utf8mb4 
    COLLATE utf8mb4_unicode_ci;
 CREATE DATABASE IF NOT EXISTS ANALYTICS_MART 
	CHARACTER SET utf8mb4 
    COLLATE utf8mb4_unicode_ci;
