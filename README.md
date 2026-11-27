# vinyl-data-platform

> 🚧 Work in progress: built step by step as a data engineering portfolio project.

A data platform built on public [Discogs](https://www.discogs.com) data that answers one question:
**which records keep getting re-pressed on vinyl, and how do their prices move?**

## Planned architecture

1. **Monthly batch:** Discogs XML dumps (CC0) → S3 → streaming parse → Parquet → Athena (Apache Iceberg tables).
2. **Daily API load:** marketplace stats for the ~50 most re-pressed masters, with rate limiting and retries.
3. **Transformations:** dbt (staging → intermediate → marts), with tests and docs on every model.
4. **Orchestration:** ECS Fargate scheduled tasks + EventBridge Scheduler.
5. **Infrastructure as code:** Terraform. **CI:** GitHub Actions.

Designed to run on the AWS Free plan with zero out-of-pocket cost.
Architecture decisions are recorded in [`docs/adr/`](docs/adr/).

## Stack

Python (uv) · dbt · Athena · Apache Iceberg · S3 · ECS Fargate · Terraform · Docker · GitHub Actions

## Data and licensing

- Discogs data dumps are published under the CC0 license.
- Marketplace data from the Discogs API is restricted: it is stored only in private storage and is never published in this repo.
