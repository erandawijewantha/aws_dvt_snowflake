# Airbnb Data Analytics Platform - AWS, DBT & Snowflake

A production-grade data analytics platform built with modern data stack tools to transform raw Airbnb data into actionable business intelligence through an efficient ELT pipeline and medallion architecture.

## 📋 Project Overview

This portfolio project demonstrates end-to-end data warehouse design and implementation using industry-standard tools and best practices. The platform ingests raw Airbnb listing and booking data, transforms it through multiple data quality layers, and delivers an optimized analytics layer with dimensional modeling.

**Business Context:** Enable data-driven decision-making for Airbnb hosts and analysts by providing a unified, trusted view of listings, bookings, and host performance metrics.

## 🏗️ Architecture

### Medallion/Layered Architecture

```
Raw Data (Staging)
        ↓
    [BRONZE LAYER]
    Raw data ingestion with minimal transformations
        ↓
    [SILVER LAYER]
    Data cleaning, standardization, and quality checks
        ↓
    [GOLD LAYER]
    Business-ready aggregated tables with dimensional modeling
```

### Data Flow

```
AWS S3 / External Data Sources
        ↓
    Snowflake Staging Schema
        ↓
    DBT Transformation Pipeline
    ├── Bronze: bronze_bookings, bronze_hosts, bronze_listings
    ├── Silver: silver_bookings, silver_hosts, silver_listings
    └── Gold: fact.sql, obt.sql (One Big Table), ephemeral helpers
        ↓
    Snowflake Analytics Ready Tables
        ↓
    BI Tools / Analytics
```

## 🛠️ Technical Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| **Data Warehouse** | Snowflake | Cloud-based |
| **Transformation** | dbt (data build tool) | 1.11.2+ |
| **Data Source** | AWS (S3/External sources) | Staging schema |
| **Language** | SQL + Jinja2 | - |
| **Python** | Python | 3.13+ |
| **Version Control** | Git | - |

## 📁 Project Structure

```
aws_dbt_snowflake_project/
├── models/
│   ├── bronze/                    # Raw data layer
│   │   ├── bronze_bookings.sql
│   │   ├── bronze_hosts.sql
│   │   └── bronze_listings.sql
│   ├── silver/                    # Cleaned & standardized
│   │   ├── silver_bookings.sql
│   │   ├── silver_hosts.sql
│   │   └── silver_listings.sql
│   ├── gold/                      # Business-ready layer
│   │   ├── fact.sql               # Fact tables
│   │   ├── obt.sql                # One Big Table (denormalized)
│   │   └── ephemeral/             # Helper tables (not materialized)
│   │       ├── bookings.sql
│   │       ├── hosts.sql
│   │       └── listings.sql
│   └── sources/
│       └── sources.yml            # Source definitions & tests
├── macros/                        # Reusable SQL functions
│   ├── generate_schema_name.sql
│   ├── multiply.sql
│   ├── tag.sql
│   ├── trimmer.sql
│   └── explore.sql
├── tests/                         # Data quality tests
│   └── source_tests.sql
├── snapshots/                     # Slowly Changing Dimensions
│   ├── dim_booking.yml
│   ├── dim_hosts.yml
│   └── dim_listings.yml
├── analyses/                      # Ad-hoc queries
├── dbt_project.yml               # Core dbt configuration
├── profiles.yml                  # Connection credentials
└── README.md
```

## 🔑 Key Features

### 1. **Medallion Architecture**
- Multi-layer approach ensuring data quality, traceability, and scalability
- Each layer serves a specific purpose in the transformation pipeline
- Clear separation of concerns and dependency management

### 2. **Advanced dbt Features**
- **Jinja2 Templating**: Dynamic SQL generation using configurations (see `obt.sql`)
- **Ephemeral Models**: Temporary tables for intermediate calculations
- **Snapshots**: SCD Type 2 implementation for tracking host and booking changes over time
- **Macros**: Reusable SQL components for common operations

### 3. **Data Quality & Testing**
- Source freshness monitoring
- Table and column-level tests
- Custom validation through SQL queries
- CI/CD ready test suite

### 4. **Dimensional Modeling**
- Fact tables for transactional events
- Dimension tables for hosts and listings
- One Big Table (OBT) for simplified analytics access
- Denormalized gold layer for BI tool integration

### 5. **Performance Optimization**
- Efficient JOIN patterns with LEFT JOINs
- Strategic materialization (table vs. ephemeral)
- Schema organization for query isolation
- Indexed tables in Snowflake

## 🚀 Getting Started

### Prerequisites

- Python 3.13+
- Snowflake account with appropriate permissions
- AWS credentials (for data ingestion)
- pip package manager

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd AWS_DBT_Snowflake
   ```

2. **Create virtual environment**
   ```bash
   python -m venv .venv
   source .venv/Scripts/activate  # Windows
   # or
   source .venv/bin/activate      # macOS/Linux
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   # or via pyproject.toml
   pip install -e .
   ```

4. **Configure Snowflake credentials**
   ```bash
   # Edit aws_dbt_snowflake_project/profiles.yml
   # Add your Snowflake credentials:
   # - account
   # - user
   # - password
   # - warehouse
   # - database
   # - schema
   ```

5. **Validate connection**
   ```bash
   dbt debug
   ```

### Running the Pipeline

```bash
# Navigate to project directory
cd aws_dbt_snowflake_project

# Run all models
dbt run

# Run specific model
dbt run --models bronze

# Run with tests
dbt run && dbt test

# Generate documentation
dbt docs generate
dbt docs serve

# Test freshness
dbt source freshness

# Run specific tests
dbt test --models silver_bookings
```

## 📊 Data Models

### Bronze Layer
- **Purpose**: Exact replica of source data
- **Models**: 
  - `bronze_bookings`: Raw booking events
  - `bronze_hosts`: Raw host information
  - `bronze_listings`: Raw property listings

### Silver Layer
- **Purpose**: Cleaned, deduplicated, and standardized data
- **Models**:
  - `silver_bookings`: Validated booking events with data quality flags
  - `silver_hosts`: Deduplicated host records with standardized fields
  - `silver_listings`: Standardized property listings with pricing tiers

### Gold Layer
- **Purpose**: Business-ready analytics tables
- **Models**:
  - `fact.sql`: Fact table with booking metrics and dimensions
  - `obt.sql`: One Big Table combining bookings, listings, and hosts
  - **Ephemeral Models**: Helper tables for complex calculations

### Dimensional Models
- **Snapshots**: Tracks historical changes in dimensions
  - `dim_booking`: Booking dimension with SCD Type 2
  - `dim_hosts`: Host profile changes over time
  - `dim_listings`: Property listing updates and price changes

## 🔍 Query Examples

### Average Rating by City
```sql
SELECT 
  city,
  AVG(review_score) as avg_rating,
  COUNT(*) as total_bookings
FROM gold.obt
WHERE booking_status = 'completed'
GROUP BY city
ORDER BY avg_rating DESC;
```

### Superhost Performance
```sql
SELECT 
  host_name,
  response_rate,
  COUNT(booking_id) as total_bookings,
  SUM(price_per_night) as revenue
FROM gold.obt
WHERE is_superhost = true
  AND created_at >= CURRENT_DATE - 90
GROUP BY host_name
ORDER BY revenue DESC;
```

## 📈 Learning Outcomes & Best Practices Demonstrated

✅ **Data Engineering Fundamentals**
- ELT pipeline design and implementation
- Medallion/Lakehouse architecture
- Data lineage and dependency management

✅ **dbt Best Practices**
- Model organization and naming conventions
- Advanced Jinja2 templating for dynamic SQL
- Test-driven data development
- Documentation and data contracts

✅ **SQL Optimization**
- Efficient JOIN strategies
- Materialization strategy selection
- Query performance tuning

✅ **Cloud Data Warehouse**
- Snowflake schema design
- Role-based access control
- Cost optimization through appropriate materialization

✅ **Data Quality**
- Comprehensive testing framework
- Data validation at each layer
- SCD implementation for dimension tracking

## 📝 Testing & Documentation

### Run full test suite:
```bash
dbt test
```

### Generate Documentation:
```bash
dbt docs generate
dbt docs serve  # View at http://localhost:8000
```

### Available Tests:
- Source freshness checks
- NOT NULL constraints
- Unique constraints
- Referential integrity
- Custom SQL tests

## 🎯 Portfolio Highlights

This project showcases:

1. **Complete Data Stack Knowledge**: From architecture design to implementation
2. **Production-Ready Code**: Following industry standards and best practices
3. **Problem-Solving**: Dynamic SQL with Jinja2, complex JOIN logic
4. **Scalability**: Architecture designed for growth and maintenance
5. **Data Quality**: Comprehensive testing and validation framework
6. **Documentation**: Self-documenting code with dbt docs

## 📚 Resources & References

- [dbt Documentation](https://docs.getdbt.com/)
- [Snowflake Documentation](https://docs.snowflake.com/)
- [Medallion Architecture Pattern](https://www.databricks.com/blog/2022/06/24/five-simple-steps-to-implementing-medallion-architecture.html)
- [dbt Best Practices](https://docs.getdbt.com/guides/best-practices)

## 🤝 Contact & Information

**Project Type**: Portfolio Data Engineering Project  
**Created**: 2026  
**Skills Demonstrated**: dbt, Snowflake, SQL, Data Architecture, ETL/ELT  

---

**Note**: This is a portfolio project demonstrating data engineering best practices. Production deployment would require additional considerations for monitoring, alerting, and compliance.
