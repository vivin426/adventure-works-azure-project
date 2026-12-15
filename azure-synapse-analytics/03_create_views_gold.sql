-- Gold layer views over the Silver Parquet files (Synapse serverless SQL pool)
-- Run each CREATE VIEW on its own (select it, then click Run).
-- Database: awdatabase | Schema gold must exist first (see 01_create_schema.sql)

------------------------
-- CREATE VIEW CALENDAR
------------------------
CREATE VIEW gold.calendar
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_Calendar/',
            FORMAT = 'PARQUET'
        ) AS QUER1

------------------------
-- CREATE VIEW CUSTOMERS
------------------------
CREATE VIEW gold.customers
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_Customers/',
            FORMAT = 'PARQUET'
        ) AS QUER1

------------------------
-- CREATE VIEW PRODUCTS
------------------------
CREATE VIEW gold.products
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_Products/',
            FORMAT = 'PARQUET'
        ) AS QUER1

------------------------
-- CREATE VIEW RETURNS
------------------------
CREATE VIEW gold.returns
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_Returns/',
            FORMAT = 'PARQUET'
        ) AS QUER1

------------------------
-- CREATE VIEW SALES
------------------------
CREATE VIEW gold.sales
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_Sales/',
            FORMAT = 'PARQUET'
        ) AS QUER1

------------------------
-- CREATE VIEW SUB_CAT
------------------------
CREATE VIEW gold.Sub_cat
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_SubCategory/',
            FORMAT = 'PARQUET'
        ) AS QUER1

------------------------
-- CREATE VIEW TERRITORIES
------------------------
CREATE VIEW gold.territories
AS
SELECT
    *
FROM
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_Territories/',
            FORMAT = 'PARQUET'
        ) AS QUER1
