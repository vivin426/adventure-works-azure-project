------------------------
-- CREATE VIEW CALENDAR
------------------------
CREATE VIEW gold.Sub_cat
AS
SELECT 
    * 
FROM 
    OPENROWSET
        (
            BULK 'https://awstorageproj.dfs.core.windows.net/silver/AdventureWorks_SubCategory',
            FORMAT = 'PARQUET'
        ) as QUER1


