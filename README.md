# 🎬 Silver Screen Analytics — dbt Pipeline

---

## 📖 Project Overview

For a major entertainment company, I was tasked with analyzing the performance of three newly acquired movie theaters in **New Jersey**, which operate under the **Silver Screen** brand. The company wanted to determine the profitability of each theater by comparing monthly film rental costs against ticket sales revenue. 

As a Business Intelligence (BI) Analyst, I developed a data transformation workflow using **dbt Cloud** and **Snowflake**. In this process, I consolidated ticket sales information from the theaters and integrated it with data from the film catalog and rental invoices to generate a unified monthly performance report.

---

## 📋 Business Problem

> *"Did it pay off to show this film last month in New Jersey?"*

Silver Screen management needed a single source of truth to answer:
- Which films generate the most revenue per location?
- How do rental costs compare against ticket sales revenue?
- What is the net profitability of (`revenue - rental_cost`) each movie per month?

---

## 🛠️ Tech Stack

| Tool | Role |
| :---| :---|
| **Snowflake** | Cloud data warehouse |
| **dbt Cloud** | Transformation orchestration |
| **SQL** | Data modeling & business logic |
| **draw.io** | Pipeline lineage documentation |

---

## 🏗️ Architecture — Medallion (3 Layers)

```
               sources.yml
                     │
                     ▼
┌──────────────────────────────────────┐
│  STAGING (materialized as views)     │
│  stg_movie_catalogue                 │
│  stg_invoices                        │
│  stg_nj001 · stg_nj002 · stg_nj003  │
└────────────────────┬─────────────────┘
                     │
                     ▼
┌──────────────────────────────────────┐
│  INTERMEDIATE (materialized as tables)│
│  int_movies_cleaned                  │
│  int_unified_ticket_sales            │  ← unifies 3 locations
│  int_monthly_rental_costs            │
└────────────────────┬─────────────────┘
                     │
                     ▼
┌──────────────────────────────────────┐
│  MARTS (materialized as tables)      │
│  fct_movie_performance_monthly       │  ← final delivery table
└──────────────────────────────────────┘
```

![Transformation Modeling](./docs/transformation_modeling.png)

---

## 📊 Final Table: `fct_movie_performance_monthly`

Granularity: One row per movie_id × month × locationNet profitability

| Column | Description |
|---|---|
| `movie_id` | Unique film identifier |
| `movie_title` | Official film title |
| `genre` | Film genre (Animation, Action, etc.) |
| `studio` | Production studio |
| `month` | Exhibition month (YYYY-MM-01) |
| `location` | Theater location (NJ_001 / NJ_002 / NJ_003) |
| `rental_cost` | Monthly rental cost paid to studio |
| `tickets_sold` | Total tickets sold at that location |
| `revenue` | Total ticket revenue |
| `net_profit` | Net profitability (revenue − rental_cost)|

---

## 🔑 Key Transformations

### 1. Unifying 3 locations with different formats

Each location delivered sales data in a different structure.

| Location | Source Format | Transformation Challenge |
|---|---|---|
| NJ_001 | Individual transactions | Aggregate by month + movie |
| NJ_002 | Daily aggregates | Re-aggregate to monthly grai |
| NJ_003 | Multi-product transactions | Filter tickets only and extract movie_id from `details` |

All three are standardized and combined via `UNION ALL` in `int_unified_ticket_sales`.

### 2. Budget & cost cleaning

Raw budget and cost fields contain currency symbols and commas (e.g., `$200,000,000`)are cleaned and cast to numeric values:

```sql
cast(
  nullif(replace(replace(budget, '$', ''), ',', ''), '') as numeric
) as budget_dollars
```

### 3. Rental cost categorization
Monthly rental costs are classified into tiers for reporting:

```sql
case
  when total_rental_cost > 200000  then 'High Cost Rental'
  when total_rental_cost >= 50000  then 'Medium Cost Rental'
  else                                  'Low Cost Rental'
end as cost_category
```

---

## ✅ Data Quality & Testing

Data quality checks are configured in schema.yml and singular tests in tests/, running automatically with dbt build:

| Test | Column | Type |
|---|---|---|
| `not_null` | movie_id, movie_title, month, location | Generic |
| `unique` | Unique film identifier in catalog / composite grain check in marts | Generic / Schema |
| `not_negative` | rental_cost, tickets_sold, revenue | **Custom singular test** |

### Custom singular test
Example singular test (tests/not_negative.sql):

```sql
-- tests/not_negative.sql
SELECT *
FROM {{ ref('fct_movie_performance_monthly') }}
WHERE rental_cost < 0
or tickets_sold < 0
   or revenue < 0 
```

If any row fails, `dbt build` halts automatically — preventing corrupt data from reaching stakeholders.

---

## 📁 Project Structure

```
silver-screen-analytics/
├── models/
│   ├── staging/
│   │   ├── stg_movie_catalogue.sql
│   │   ├── stg_invoices.sql
│   │   ├── stg_nj001.sql
│   │   ├── stg_nj002.sql
│   │   └── stg_nj003.sql
│   ├── intermediate/
│   │   ├── int_movies_cleaned.sql
│   │   ├── int_unified_ticket_sales.sql
│   │   └── int_monthly_rental_costs.sql
│   └── marts/
│       └── fct_movie_performance_monthly.sql
├── tests/
│   └── not_negative.sql
├── docs/
│   └── transformation_modeling.png
├── sources.yml
├── schema.yml
├── dbt_project.yml
└── README.md
```

---

## 📦 Data Sources

| Source | Description | Rows |
|---|---|---|
| `movie_catalogue` | 2024 films rented by Silver Screen | 22 |
| `invoices` | Monthly rental invoices per location | 159 |
| `nj_001` | Individual transactions — Location 1 | 112,323 |
| `nj_002` | Daily sales aggregates — Location 2 | 1,478 |
| `nj_003` | Multi-product transactions — Location 3 | 212,250 |

---

## ⚙️ How to Run

```bash
# Install dbt with Snowflake adapter
pip install dbt-snowflake

# Test connection
dbt debug

# Run all models
dbt run

# Run models + tests
dbt build
```

---

Note: Requires a Snowflake account and a local profiles.yml configuration.

## 🔒 Security Note

Credential files (*.json, profiles.yml, .env) are excluded via .gitignore and must never be committed to version control.
  
                                        
