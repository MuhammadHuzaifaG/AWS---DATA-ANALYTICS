# AWS---DATA-ANALYTICS

# Global Economic & Demographic Intelligence Platform (RDS-to-Aurora Analytics Pipeline)
TECH SLACK: MariaDB, AWS RDS, SQL

### Connection to Database
sudo su -
cd /home/ec2-user/
mysql -u root --password='password' 
## BASELINE INVENTORY
Core Dataset: country table (Code, Name, Continent—noting the lab's Conitinent typo—Region, SurfaceArea, IndepYear, Population, LifeExpectancy, GNP, GNPOld, LocalName, GovernmentForm, Capital, Code2).

## Staging & EDA SQL on world.country
	Snapshot world.country into Staging
	Schema, Key, and Encoding Audit
	Completeness, Zero-Trap, and Sentinel-Value Profiling
## DATA CLEANSING

### Credit [@Learn Tech Global](https://www.linkedin.com/company/learntechglobal/)
