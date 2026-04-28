# 🎬 Silver Screen Analytics — dbt Pipeline

A production-grade data transformation pipeline built with **dbt Core + Snowflake** for a chain of movie theaters in New Jersey. The pipeline consolidates ticket sales from three locations with movie catalog data and rental invoices to produce a unified monthly performance report.

---

## 📋 Business Problem

> *"Did it pay off to show this film last month in New Jersey?"*

Silver Screen management needed a single source of truth to answer:
- Which films generate the most revenue per location?
- How do rental costs compare against ticket sales revenue?
- What is the net profitability of each movie per month?

---

## 🛠️ Tech Stack

| Tool | Role |
|---|---|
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
| `net_profit` | revenue − rental_cost |

**Granularity:** one row per `movie_id × month × location`

---

## 🔑 Key Transformations

### Unifying 3 locations with different formats

The most complex challenge: each location delivered data in a completely different structure.

| Location | Format | Challenge |
|---|---|---|
| NJ_001 | Individual transactions | Aggregate by month + movie |
| NJ_002 | Daily aggregates | Re-aggregate to monthly |
| NJ_003 | Multi-product transactions | Filter tickets only, extract movie_id from `details` |

All three are unified via `UNION ALL` in `int_unified_ticket_sales`.

### Budget & cost cleaning

Raw budget fields contain currency symbols and commas (e.g. `$200,000,000`):
```sql
cast(
  nullif(replace(replace(budget, '$', ''), ',', ''), '') as numeric
) as budget_dollars
```

### Rental cost categorization

```sql
case
  when total_rental_cost > 200000  then 'High Cost Rental'
  when total_rental_cost >= 50000  then 'Medium Cost Rental'
  else                                  'Low Cost Rental'
end as cost_category
```

---

## ✅ Data Quality & Testing

Tests are defined in `schema.yml` and run automatically with `dbt build`:

| Test | Column | Type |
|---|---|---|
| `not_null` | movie_id, movie_title, month, location | Generic |
| `unique` | movie_id | Generic |
| `not_negative` | rental_cost, tickets_sold, revenue | **Custom** |

### Custom singular test

```sql
-- tests/not_negative.sql
SELECT *
FROM {{ ref('fct_movie_performance_monthly') }}
WHERE rental_cost < 0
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

> **Note:** Requires a Snowflake account and a configured `profiles.yml`.  
> Never commit credential files (`*.json`, `profiles.yml`) to the repository.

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

## 🔒 Security Note

Credential files (Google/Snowflake service account keys) are excluded via `.gitignore` and must never be committed to version control.
  
                                        
