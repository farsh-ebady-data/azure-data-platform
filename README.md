# Azure Data Platform

Reference layout for an Azure lakehouse: **Azure Data Factory** ingestion into
**ADLS Gen2** medallion zones, **Databricks** transformation with **Unity Catalog**
governance, and **Synapse** (serverless SQL) as a serving layer for BI.

## Flow
```
Sources ─▶ ADF pipelines (copy + CDC watermark) ─▶ ADLS bronze/
        ─▶ Databricks jobs (Silver/Gold Delta)  ─▶ ADLS silver/ gold/
        ─▶ Synapse serverless external tables   ─▶ Power BI / analysts
        Unity Catalog governs Databricks access; RBAC + ACLs govern ADLS
```

## What's in here
- `adf/pipeline_ingest.json` — parameterized ADF pipeline (watermark incremental copy).
- `adf/notes.md` — trigger, retry, and alerting patterns.
- `synapse/external_tables.sql` — serverless SQL over Gold Delta/Parquet.
- `databricks/job_config.json` — Databricks Workflow definition (Bronze→Silver→Gold).
- `infra/main.bicep` — ADLS + ADF + Synapse workspace skeleton.

## Notes
- ADF is the ingestion/orchestration layer; heavy transformation lives in Databricks
  (PySpark) where it's testable and version-controlled — see the
  [databricks-lakehouse](../databricks-lakehouse) project for that code.
- Watermark-based incremental loads keep source impact low and reruns idempotent.
