# ADF patterns

- **Parameterized pipelines**: one ingest pipeline, many tables via parameters +
  a control table (source, watermark column, target zone, schedule).
- **Watermark increments**: only pull rows newer than the last successful watermark;
  advance the watermark only after the copy + validation succeed.
- **Retries with backoff** on copy activities; alert on final failure, not first retry.
- **Self-hosted IR** only where sources are on-prem; managed VNet IR otherwise.
- **CI/CD**: ADF artifacts in Git, promoted via ARM/Bicep parameter files per env.
