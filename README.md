# Adventure Works: End-to-End Azure Data Engineering Project

An end-to-end data pipeline on Azure that ingests Adventure Works sales data from GitHub, cleans it with PySpark, exposes it through SQL, and reports on it in Power BI. It follows the **medallion architecture** (Bronze, Silver, Gold).

> Built while following Ansh Lamba's Azure end-to-end data engineering tutorial. The source CSV files come from his public Adventure Works repository.

## Architecture

```mermaid
flowchart LR
    A[GitHub<br/>CSV files] -->|Azure Data Factory<br/>Lookup + ForEach + Copy| B[(Bronze<br/>raw CSV)]
    B -->|Azure Databricks<br/>PySpark| C[(Silver<br/>Parquet)]
    C -->|Synapse serverless SQL<br/>views + external table| D[(Gold<br/>gold schema)]
    D -->|SQL Server connector| E[Power BI report]
```

## Tools used

| Layer | Tool |
|---|---|
| Ingestion | Azure Data Factory |
| Storage | Azure Data Lake Storage Gen2 (containers: `parameter`, `bronze`, `silver`, `gold`) |
| Transformation | Azure Databricks (PySpark) |
| Serving | Azure Synapse Analytics (serverless SQL pool) |
| Reporting | Power BI Desktop |
| Source control | GitHub (Data Factory is connected to this repo) |

## How each layer works

### 1. Ingestion to Bronze (Azure Data Factory)

The `dynamicGitToRaw` pipeline loads all 10 source files without one copy activity per file:

1. **Lookup** (`LookupGit`) reads a `git.json` parameter file from the `parameter` container. Each entry has a relative URL, a sink folder and a sink file name.
2. **ForEach** (`ForEachGit`) loops over that list.
3. **Copy** (`DynamicCopy`) downloads each CSV over HTTP from `raw.githubusercontent.com` and writes it to the `bronze` container, using dataset parameters for the URL, folder and file name.

The simpler `GitToRaw` pipeline is the first version: a single copy activity for one file (products).

Files loaded: Calendar, Customers, Product Categories, Product Subcategories, Products, Returns, Sales 2015, Sales 2016, Sales 2017 and Territories.

### 2. Silver (Azure Databricks)

The `silver_layer.ipynb` notebook connects to the storage account with a service principal (OAuth), reads each Bronze CSV into a Spark DataFrame, applies transformations, and writes **Parquet** to the `silver` container.

| Dataset | Transformation |
|---|---|
| Calendar | Adds `Month` and `Year` columns from the date |
| Customers | Builds a `FullName` column from prefix, first name and last name |
| Products | Cleans `ProductSKU` and `ProductName` by splitting the text |
| Sales | Combines the 2015, 2016 and 2017 files, converts `stockDate` to a timestamp, replaces `S` with `T` in `OrderNumber`, and adds a `Multiply` column (`OrderLineItem` x `OrderQuantity`) |
| Returns, Territories, Product Categories, Subcategories | Written to Silver as they are |

### 3. Gold (Azure Synapse Analytics)

Scripts are in `azure-synapse-analytics/`, in the order to run them:

| File | What it does |
|---|---|
| `01_create_schema.sql` | Creates the `gold` schema |
| `02_credential_and_data_source.sql` | Creates a managed-identity credential, external data sources for `silver` and `gold`, a Parquet file format, and an external table `gold.extsales` (CETAS) |
| `03_create_views_gold.sql` | Creates views over the Silver Parquet files with `OPENROWSET` |
| `04_external_table.sql` | Creates the database master key (password removed) |

Views hold no data of their own. They are saved queries over the Silver files, so they always show the latest Silver data. The external table `gold.extsales` writes its results back to the `gold` container as Parquet.

### 4. Reporting (Power BI)

`adventure_works_report.pbix` connects to the Synapse serverless SQL endpoint and reads `gold.extsales`. The report shows orders by year, customers over time, and a total-customers KPI card.

## Repository structure

```
.
├── README.md
├── adventure_works_report.pbix
├── azure-databricks/
│   └── silver_layer.ipynb
├── azure-synapse-analytics/
│   ├── 01_create_schema.sql
│   ├── 02_credential_and_data_source.sql
│   ├── 03_create_views_gold.sql
│   └── 04_external_table.sql
├── data_factory/            (pipelines, datasets, linked services, exported from ADF Git integration)
└── screenshots/
```

## Screenshots

<!-- Replace these with your own screenshot files in /screenshots -->
![Data Factory pipeline run](screenshots/adf_pipeline_success.png)
![Databricks Silver notebook](screenshots/databricks_silver.png)
![Synapse views returning data](screenshots/synapse_views.png)
![Power BI report](screenshots/powerbi_report.png)

## What I learned

- Building a metadata-driven pipeline in Data Factory (Lookup + ForEach + parameterised datasets) instead of one activity per file.
- Medallion architecture: raw CSV in Bronze, cleaned Parquet in Silver, query-ready tables in Gold.
- Connecting Databricks to Data Lake Storage with a service principal, and Synapse with a managed identity.
- Querying a data lake with serverless SQL (`OPENROWSET`, external tables, CETAS).
- Debugging: a `404 Not Found` in Data Factory turned out to be a **renamed GitHub username** in the tutorial's `git.json`, not a pipeline fault. Opening the full URL in a browser found it quickly.
- Keeping secrets out of source control: GitHub secret scanning caught a client secret in a notebook before it went public, so I replaced credentials with placeholders.

## Setup notes

- All credentials are replaced with placeholders such as `<YOUR-CLIENT-SECRET>` and `<YOUR-PASSWORD>`. To run this yourself you need your own storage account, service principal and Synapse workspace.
- The Azure resources were created on a temporary free trial subscription, so the pipelines cannot be run from this repository alone.
