# 🎬 Silver Screen Analytics — dbt Pipeline

## 📖 Project Overview

For a major entertainment company, I analyzed the performance of three newly acquired movie theaters in **New Jersey**, operating under the **Silver Screen** brand. The goal: determine the profitability of each theater by comparing monthly film rental costs against ticket sales revenue.

As a Business Intelligence (BI) Analyst, I built a data transformation workflow with **dbt Core** and **Snowflake**. It consolidates ticket sales from the three theaters, joins them with the film catalogue and rental invoices, and produces one unified monthly performance table.

## 📋 Business Problem

> *"Did it pay off to show this film last month in New Jersey?"*

Management needed a single source of truth to answer:
- Which films generate the most revenue per location?
- How do rental costs compare against ticket sales revenue?
- What is the net profitability (`revenue - rental_cost`) of each movie per month?

## 🛠️ Tech Stack

| Tool | Role |
| :--- | :--- |
| **Snowflake** | Cloud data warehouse |
| **dbt Core** (≥ 1.10.5) | Transformation, testing and lineage |
| **SQL / Jinja** | Data modeling, business logic, reusable macros |
| **draw.io** | Pipeline lineage documentation |

## 🏗️ Architecture — Medallion (3 layers)

```
               models/sources.yml
                     │
                     ▼
┌─────────────────────────────────────────┐
│  STAGING (views)                        │
│  stg_movie_catalogue                    │
│  stg_invoices                           │
│  stg_nj001 · stg_nj002 · stg_nj003      │
└────────────────────┬────────────────────┘
                     ▼
┌─────────────────────────────────────────┐
│  INTERMEDIATE (tables)                  │
│  int_movies_cleaned                     │
│  int_unified_ticket_sales               │   ← unifies 3 locations
│  int_monthly_rental_costs               │
└────────────────────┬────────────────────┘
                     ▼
┌─────────────────────────────────────────┐
│  MARTS (tables)                         │
│  fct_movie_performance_monthly          │  ← final delivery table
└─────────────────────────────────────────┘
```

![Transformation Modeling](./docs/transformation_modeling.png)
Transformation flow: sources → staging → intermediate → mart (editable source: docs/transformation_modeling.drawio). The exact model dependencies, generated from the dbt manifest, are in docs/model_lineage.png.

**Layer responsibilities**
- **Staging:** one model per source. Only trimming, renaming, type casting and money-format cleaning. No business rules.
- **Intermediate:** business rules (defaults, validation, unification, aggregation).
- **Marts:** the final table consumed by analysts and BI tools.

## 📊 Final Table: `fct_movie_performance_monthly`

**Grain:** one row per `movie_id` × `month` × `location`.

| Column | Description |
|---|---|
| `movie_id` | Unique film identifier |
| `movie_title` | Official film title |
| `genre` | Film genre (Animation, Action, etc.) |
| `studio` | Production studio |
| `month` | Exhibition month (first day of the month) |
| `location` | Theater location (`NJ_001` / `NJ_002` / `NJ_003`) |
| `rental_cost` | Monthly rental cost paid to the studio |
| `tickets_sold` | Total tickets sold at that location |
| `revenue` | Total ticket revenue |
| `net_profit` | Net profitability (`revenue − rental_cost`) |

## 📌 Project Status

This pipeline was originally built and run on Snowflake and dbt trial accounts. Those cloud environments are no longer active, so the repository contains the code, tests and documentation, but not the raw data or query results.

## 🔑 Key Transformations

### 1. Unifying 3 locations with different formats

| Location | Source format | Transformation challenge |
|---|---|---|
| NJ_001 | Individual transactions | Aggregate by month + movie |
| NJ_002 | Daily aggregates | Re-aggregate to monthly grain |
| NJ_003 | Multi-product transactions | Keep tickets only and extract `movie_id` from `details` |

All three are standardized and combined with `UNION ALL` in `int_unified_ticket_sales`.

### 2. Money cleaning with a reusable macro

Raw amounts can contain currency symbols and commas (e.g. `$200,000,000`). The `clean_money` macro (`macros/clean_money.sql`) converts them to numeric values and is reused for budgets, rental costs and sales amounts:

```sql
{{ clean_money('budget') }} as budget_dollars
```

### 3. Rental cost categorization

```sql
case
  when total_rental_cost > 200000  then 'High Cost Rental'
  when total_rental_cost >= 50000  then 'Medium Cost Rental'
  else                                  'Low Cost Rental'
end as cost_category
```

### 4. Design decisions

- **Full outer join in the mart.** A film that was invoiced in a month with *zero* ticket sales is the worst case for the business. Joining from sales only would hide that loss, so sales and costs are combined with a `FULL OUTER JOIN` (missing values become 0).
- **Negative invoice amounts.** They are converted to positive values (`abs`), assuming a sign error. If your data contains credit notes, change this rule. Raw negatives are flagged with a warning test on `stg_invoices`.

## ✅ Data Quality & Testing

Tests are declared in `models/schema.yml`, with custom tests in `tests/`. `dbt build` runs models and tests in dependency order and **skips downstream models when a test fails**, so bad data does not reach the final table.

| Test | Where | Type |
|---|---|---|
| `not_null`, `unique` | `movie_id` in catalogue models | Generic |
| `not_null` | `movie_id`, `movie_title`, `month`, `location` in the mart | Generic |
| `accepted_values` | `location` ∈ {NJ_001, NJ_002, NJ_003} | Generic |
| `unique_combination` | Grain of intermediate and mart models | Custom generic (`tests/generic/`) |
| `not_negative` | `rental_cost`, `tickets_sold`, `revenue` | Custom generic (`tests/generic/`) |
| `assert_mart_reconciles_with_intermediate` | Mart totals = intermediate totals | Custom singular (`tests/`) |

```sql
-- tests/generic/not_negative.sql
{% test not_negative(model, column_name) %}
select * from {{ model }} where {{ column_name }} < 0
{% endtest %}
```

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
│   ├── marts/
│   │   └── fct_movie_performance_monthly.sql
│   ├── sources.yml
│   └── schema.yml
├── macros/
│   └── clean_money.sql
├── tests/
│   ├── generic/
│   │   ├── not_negative.sql
│   │   └── unique_combination.sql
│   └── assert_mart_reconciles_with_intermediate.sql
├── docs/
│   └── transformation_modeling.png
├── dbt_project.yml
├── .gitignore
└── README.md
```

## 📦 Data Sources

| Source | Description | Rows |
|---|---|---|
| `movie_catalogue` | 2024 films rented by Silver Screen | 22 |
| `invoices` | Monthly rental invoices per location | 159 |
| `nj_001` | Individual transactions — Location 1 | 112,323 |
| `nj_002` | Daily sales aggregates — Location 2 | 1,478 |
| `nj_003` | Multi-product transactions — Location 3 | 212,250 |

## ⚙️ How to Run

```bash
# 1. Install dbt with the Snowflake adapter
pip install dbt-core dbt-snowflake

# 2. Create ~/.dbt/profiles.yml with a profile named "default" (see note below)

# 3. Test the connection
dbt debug

# 4. Run models + tests
dbt build
```

> Requires a Snowflake account with the raw tables loaded in `SILVERSCREEN_DB.PUBLIC`. The `profiles.yml` lives outside the repository.

## 🔒 Security Note

Credential files (`profiles.yml`, `.env`, `*.json`) are excluded via `.gitignore` and must never be committed.
