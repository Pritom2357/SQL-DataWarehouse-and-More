# Sales Data Warehouse

![Two charts: bikes are a quarter of items sold but almost all of the money, and 9% of customers bring 37% of sales](docs/cover.jpg)

A SQL Server project that takes six messy exports from a bike shop's systems, cleans them, joins them, and answers plain business questions such as "what earns the money?" and "which customers matter most?".

## The problem

A shop's data usually sits in more than one system. Here, one system (the CRM) holds customers, products and sales. Another (the ERP) holds birthdays, countries and product categories. They do not agree with each other:

- the same customer appears more than once
- the same country is written in several ways, for example `US`, `USA` and `United States`
- customer IDs have a different format in each system
- some sales have a missing price, or a total that does not match quantity × price
- some order dates are not real dates

If you add up numbers straight from these files, you get answers you cannot trust.

## The solution

The data moves through three steps, and each step has one job.

| Step | What happens | Like in a kitchen |
| --- | --- | --- |
| **Bronze** | Load the files exactly as they came | Groceries on the counter |
| **Silver** | Remove duplicates, fix spellings, dates and totals | Washed and chopped |
| **Gold** | Join everything into customers, products and sales | Ready to serve |

![How the six source files flow through bronze, silver and gold](docs/data-flow.png)

## The thinking behind it

- **Keep the raw copy.** Bronze is never edited. If a cleaning rule turns out to be wrong, I can fix the rule and run it again without asking for the files again.
- **Clean once, use everywhere.** Every report reads from gold, so two reports cannot disagree because each cleaned the data in its own way.
- **Let one system fill the other's gaps.** The CRM did not know the gender of 4,569 customers. The ERP knew almost all of them.
- **One sales table in the middle, with customers and products around it.** This layout is called a star schema. It keeps questions like "sales by country" short to write.

## The results

**What the cleaning changed**

| | Before | After |
| --- | --- | --- |
| Customer rows | 18,494 | 18,484 (duplicates and blanks removed) |
| Customers with unknown gender | 4,569 | 15 |
| Ways of writing a country | 10 | 7 (six countries and "n/a") |
| Sales rows with a wrong or missing total or price | 35 | 0 |

**What the data says** (December 2010 to January 2014, 27,659 orders)

- **Bikes bring 96% of the money** but are only a quarter of the items sold. Accessories are 60% of the items and 2% of the money.
- **9% of customers bring 37% of sales.** These are people who have been buying for a year or more and have spent over 5,000.
- **The United States and Australia are almost equal**, at about 9.2 and 9.1 million each out of 29.4 million in total.
- **2013 was the big year**: 16.3 million, against 5.8 million in 2012.

| Items sold against money earned | Customers against money earned |
| --- | --- |
| ![Bikes, accessories and clothing](docs/categories.png) | ![Customer groups](docs/segments.png) |

> **How these numbers were checked.** The same steps were rebuilt in DuckDB, a small database that needs no server, and the numbers were read from there. That check also turned up three mistakes in the SQL Server scripts (gender and marital status were swapped, a running total restarted every month, and customers at exactly 5,000 fell in the wrong group). They are corrected in this repo, but the corrected scripts have not been run on SQL Server yet.

## Run it yourself

You need SQL Server and SQL Server Management Studio.

> ⚠️ `initial query.sql` **deletes** any database called `DataWarehouse` before it creates a new one.

1. Copy the `datasets` folder to `C:\DataWarehouse\datasets`, or change the paths in `scripts/bronze/bulk insert.sql`.
2. Run `initial query.sql` to create the database.
3. Run `datasets/bronze_layer.sql`, then `scripts/bronze/bulk insert.sql` to load the raw files.
4. Run `scripts/silver/DDL.sql`, then `scripts/silver/entry.sql` to clean them.
5. Run `scripts/gold/stage.sql` to build the final tables. Then open anything in `EDA/` and start asking questions.

## What is in each folder

| Folder | Contents |
| --- | --- |
| `datasets/` | The six source files and the raw table definitions |
| `scripts/` | The bronze, silver and gold steps |
| `EDA/` | The questions: basic totals, trends over time, customer groups, and a customer report |
| `docs/` | Charts and diagrams, including [a comparison of warehouse designs](docs/architecture-options.png) |

## Credits

I built this while following [this YouTube series](https://www.youtube.com/playlist?list=PLNcg_FV9n7qZY_2eAtUzEUulNjTJREhQe) to learn data warehousing. The three-step design is known as the [medallion architecture](https://learn.microsoft.com/en-us/azure/databricks/lakehouse/medallion).
