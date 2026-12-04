# ADR-001: Cloud provider

- Status: Accepted
- Date: 2026-11-25

## Context

The project started on Google Cloud: a GCP project was created and BigQuery was the planned warehouse.
The project has a hard constraint: **zero out-of-pocket cost**. It must run entirely on free tiers or free credits.

To activate the GCP free trial (USD 300 in credits), Google required a one-time USD 30 prepayment for the
available payment method. It is refundable when the billing account is closed, but it still means paying
up front, which breaks the constraint.

## Decision

Move the project to **AWS on the Free plan**, which needs no payment method and includes USD 100 in credits
(plus up to USD 100 more from activities) for six months.

The GCP architecture maps to AWS as follows:

| Role | GCP (before) | AWS (now) |
|---|---|---|
| Data lake | Cloud Storage | S3 |
| Warehouse | BigQuery | Athena + Apache Iceberg tables + Glue Data Catalog |
| Scheduled jobs | Cloud Run jobs + Cloud Scheduler | ECS Fargate scheduled tasks + EventBridge Scheduler |
| Secrets | Secret Manager | SSM Parameter Store (SecureString) |
| dbt adapter | dbt-bigquery | dbt-athena |

## Alternatives considered

- **GCP free trial with the USD 30 prepayment.** It would keep the original design, but it requires paying
  up front. Rejected because of the zero-cost constraint.
- **BigQuery sandbox (GCP with no billing account).** It is free and needs no card, but its limits rule it out:
  a lifetime storage quota of 10 GiB that is not restored when data is deleted, no DML (so no dbt incremental
  models or snapshots, which rely on `MERGE`), and tables that expire after 60 days. Without billing there is
  also no Cloud Storage, Cloud Run, Cloud Scheduler or Secret Manager. Rejected: about half of the project
  would not fit.
- **A fully local stack (DuckDB + dbt-duckdb + GitHub Actions).** Free, but it drops the cloud part of the
  project, which is a core learning goal. Kept as a fallback if Athena had been blocked on the Free plan.

## Consequences

**Positive**

- Zero out-of-pocket cost: with no payment method on file, AWS cannot charge anything. When the credits or
  the six months run out, the account is suspended, not billed.
- Athena with Iceberg tables supports `MERGE`, so dbt incremental models and snapshots work.
- Most of the stack is cloud-agnostic and unchanged: Python, dbt, Terraform, Docker and GitHub Actions.
  Terraform also lets the switch reuse the same tool, with a different provider.

**Negative and accepted risks**

- The project no longer practices the same cloud as the planned GCP certification.
- The new AWS sign-up experience fixes the region to `us-east-2` (Ohio), assigned by country. It cannot be changed.
- The Free plan account is suspended around 2027-05-25. Since all infrastructure is in Terraform, it can be
  recreated in another account; before that date, screenshots and the dbt docs site should be saved.
- By default, any code in the project can access every resource in it. We counter this with our own
  least-privilege IAM roles, defined in Terraform.
- Some services are Paid plan only (for example Redshift, EMR and Kinesis). None of them are needed.
