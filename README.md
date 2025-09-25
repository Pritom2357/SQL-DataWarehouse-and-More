# Data Warehouse + EDA Project

This project is my attempt at building a modern SQL Server–based data warehouse, following the **Medallion architecture** (bronze → silver → gold). The goal? Take raw CRM and ERP exports, turn them into analytics-ready tables (dimensions + facts), and then explore them with reproducible SQL notebooks.

---

## What even is a data warehouse?

A data warehouse is basically the **central brain** of analytics. Instead of keeping data scattered across different apps, you pull everything into one place that’s optimized for analysis (not transactions). Once there, you can run reporting, BI dashboards, or dig into historical trends without messing with the production systems.

---

## Types or Architecture:
![architecture_image](./image.png)

Will be following Medallion Approach in here.

## Repo structure

Here’s how I organized things:

| Path                   | What it’s for                                                                                           | Key SQL bits                                             |
| ---------------------- | ------------------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `initial query.sql`    | Bootstraps the whole warehouse from scratch. Drops & recreates the `DataWarehouse` + medallion schemas. | Safety-first reset script.                               |
| `datasets/`            | Raw source files                                                         | `scripts/bronze_layer.sql` mirrors the CSV schema.      |
| `datasets/source_crm/` | CRM extracts – customers, products, sales.                                                              | `cust_info.csv`, `prd_info.csv`, `sales_details.csv`.    |
| `datasets/source_erp/` | ERP master data – demographics, locations, product categories.                                          | `CUST_AZ12.csv`, `LOC_A101.csv`, `PX_CAT_G1V2.csv`.      |
| `scripts/bronze/`      | Loading raw files into staging.                                                                         | `bulk insert.sql`, `bronze_layer.sql`.                   |
| `scripts/silver/`      | Cleaning + standardizing before analytics.                                                              | `DDL.sql`, `entry.sql`, `cleanup.sql`.                   |
| `scripts/gold/`        | Building gold-layer dimensional views.                                                                  | `stage.sql`.                                        |
| `EDA/`                 | Notebook-style exploration scripts.                                                                     | `explore.sql`, `advanced_analysis.sql`, `reporting.sql`. |
| `image.png`            | Quick cheat-sheet comparing Inmon, Kimball, Data Vault, and Medallion.                                  | —                                                        |

---

## Medallion data flow

![Medallion_dataflow](./image%20copy.png)

* **Bronze** → dump everything raw, no judgment.
* **Silver** → fix casing, dedupe, standardize IDs, etc.
* **Gold** → dimensional views (facts + dims) ready for BI dashboards.

---

## Datasets at a glance

| File                | Rows   | Columns | Notes                                                |
| ------------------- | ------ | ------- | ---------------------------------------------------- |
| `cust_info.csv`     | 18,494 | 7       | CRM customer profiles. Messy casing + marital flags. |
| `prd_info.csv`      | 398    | 8       | Product catalog snapshots, effective dates included. |
| `sales_details.csv` | 60,399 | 9       | Transaction-level orders.                            |
| `CUST_AZ12.csv`     | 18,484 | 3       | ERP demographics keyed by ERP IDs.                   |
| `LOC_A101.csv`      | 18,485 | 2       | Country mappings with messy abbreviations.           |
| `PX_CAT_G1V2.csv`   | 37     | 4       | Product categories.                                  |


Relationships:

* CRM and ERP customer IDs don’t match 1:1 — silver fixes that with standardization.
* Product categories come from parsing CRM keys and linking them with ERP refs.
* Sales facts tie back to both customers and products → classic star schema.

---

## SQL asset catalog

| File                             | Layer     | What it does                                          |
| -------------------------------- | --------- | ----------------------------------------------------- |
| `initial query.sql`              | Admin     | Nukes + rebuilds DB & schemas.                        |
| `scripts/bronze_layer.sql`      | Bronze    | DDL for raw staging tables.                           |
| `scripts/bronze/bulk insert.sql` | Bronze    | Procedure `bronze.load_bronze` to bulk-load CSVs.     |
| `scripts/silver/DDL.sql`         | Silver    | Creates curated tables w/ audit columns.              |
| `scripts/silver/entry.sql`       | Silver    | `silver.load_silver`: trims, dedupes, fixes.          |
| `scripts/silver/cleanup.sql`     | Silver QA | Spot-checks bronze messiness.                         |
| `scripts/silver/SQLQuery3.sql`   | Bronze QA | Quick “first 10 rows” checks.                         |
| `scripts/gold/initialize.sql`    | Gold      | Builds `dim_customers`, `dim_products`, `fact_sales`. |
| `EDA/explore.sql`                | EDA       | Basic KPIs + schema exploration.                      |
| `EDA/advanced_analysis.sql`      | EDA       | Trends, segmentation, rankings.                       |
| `EDA/reporting.sql`              | Reporting | Customer KPI view for BI dashboards.                  |

---

## How to actually run this

1. **Bootstrap**
   Run `initial query.sql` → `scripts/bronze_layer.sql`.
2. **Load raw data**
   Adjust file paths → run `bronze.load_bronze`.
3. **Silver cleanup**
   Run `DDL.sql` once → call `silver.load_silver`.
4. **Gold views**
   Run `initialize.sql` to refresh fact/dim views.
5. **Explore & report**
   Play with `explore.sql` and `advanced_analysis.sql`.
  

---

## EDA goodies

* `explore.sql` → quick schema + KPIs.
* `advanced_analysis.sql` → trends, running totals, segmentations.
* `reporting.sql` → pre-aggregated customer KPIs (recency, frequency, monetary value).

---

## References

* [YouTube series I followed](https://www.youtube.com/playlist?list=PLNcg_FV9n7qZY_2eAtUzEUulNjTJREhQe)
* [Medallion architecture](https://learn.microsoft.com/en-us/azure/databricks/lakehouse/medallion)

