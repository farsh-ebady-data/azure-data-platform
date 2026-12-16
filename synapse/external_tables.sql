-- Synapse serverless SQL: query Gold-zone Parquet in ADLS without loading it
CREATE DATABASE IF NOT EXISTS analytics;
GO
USE analytics;
GO
CREATE EXTERNAL DATA SOURCE gold_zone
WITH (LOCATION = 'https://<storage>.dfs.core.windows.net/gold');
GO
CREATE EXTERNAL TABLE dbo.fct_orders (
    order_id    VARCHAR(64),
    customer_id VARCHAR(64),
    order_date  DATE,
    quantity    INT,
    line_total  DECIMAL(18,2)
)
WITH (
    LOCATION = 'fct_orders/',
    DATA_SOURCE = gold_zone,
    FILE_FORMAT = ParquetFormat
);
GO
-- Partition pruning via filepath() keeps scans (and cost) down
SELECT order_date, SUM(line_total) AS revenue
FROM OPENROWSET(
    BULK 'https://<storage>.dfs.core.windows.net/gold/fct_orders/dt=*/*.parquet',
    FORMAT = 'PARQUET'
) AS orders
WHERE orders.filepath(1) >= '2026-01-01'
GROUP BY order_date;
