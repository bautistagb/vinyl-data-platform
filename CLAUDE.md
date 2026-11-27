# CLAUDE.md — vinyl-data-platform

Personal working agreement (private, not committed): @notes/MENTORING.md

## Language
- **Everything that lives in the repo is in English:** code, comments, commit messages, README, docs, ADRs, dbt descriptions, PR texts.
- Conversation with me happens in Spanish.
- Private files in `notes/` (git-ignored) are in Spanish.

## What we are building
A vinyl data platform built on Discogs data, on AWS (Free plan: zero out-of-pocket budget, see ADR-001).

**Question it answers:** which records keep getting re-pressed on vinyl, and how do their prices move?

1. **Monthly batch:** Discogs XML dumps from data.discogs.com (CC0 license) → S3 (raw) → streaming parse → Parquet → Athena (Iceberg tables, Glue Data Catalog).
   Filter **vinyl only** (lower cost, sharper analysis).
2. **Daily API load:** a tracking list **derived from the data itself**: the ~50 masters with the most vinyl pressings worldwide
   (from the batch mart `mart_tracked_masters`) → **all their versions** → marketplace stats.
   Respect the rate limit (60 req/min authenticated): throttling, retries with exponential backoff, incremental loads.
3. **dbt (Athena):** staging (releases, artists, labels, masters) → intermediate (release-artist and release-label bridges, genres, styles, formats)
   → marts (pressings by country/year, label catalogs, reissues by decade, tracked masters, price history of tracked masters).
   Snapshots for month-over-month changes. Tests and docs on every model.
4. **Orchestration:** ECS Fargate scheduled tasks + EventBridge Scheduler (not MWAA/Airflow: too expensive for this scope;
   not Lambda: the daily API load exceeds its 15-minute limit).
5. **Infrastructure as code:** everything in Terraform (S3 buckets, Glue databases, IAM roles, ECR, ECS tasks, scheduler, budgets).
6. **CI:** GitHub Actions (lint, tests, `dbt build` on dev, `terraform plan`).

Next phase: an AI agent that queries the warehouse and the API (with guardrails and evals).

## Stack
Python (uv), dbt-athena, Athena, Apache Iceberg, Glue Data Catalog, S3, ECS Fargate, ECR, EventBridge Scheduler,
SSM Parameter Store, Terraform, Docker, GitHub Actions.
Environment: Windows 11 + **WSL2 (Ubuntu)**. The repo lives on the Linux filesystem (`~/projects/vinyl-data-platform`), not under `/mnt/c`.

## AWS account constraints
- The account uses AWS's new sign-up experience ("projects"): no root user (an AWS Builder ID owns it), MFA enabled.
- **Region is fixed to `us-east-2` (Ohio)** and cannot be changed. All regional resources go there.
- Local auth: `aws login --remote` (temporary credentials, 12 h). **No long-lived access keys**, ever.
- The account ID is never hardcoded or committed: Terraform reads it at runtime (`aws_caller_identity`).
- **Never upgrade to the Paid plan or "activate advanced features"** (irreversible and ends the zero-cost guarantee).
- By default, project code can access every resource in the project. We override that with our own least-privilege IAM roles.

## Non-negotiable rules
- **Privacy:** the project uses and shows no personal data of mine (no collection, wantlist, Discogs username or musical taste)
  in code, data, commits or docs. The Discogs token is only used to authenticate requests for public data.
- **Secrets:** never in code or git. Locally: `.env`. In the cloud: SSM Parameter Store (SecureString). The Discogs token is `DISCOGS_TOKEN`.
- **`.gitignore` must always include** `.env`, `notes/`, Terraform state and local credentials.
- **Marketplace data** (prices, stats) is "Restricted Data" under the Discogs API terms of use:
  store it only in private S3 buckets and Glue databases, and **never** publish it in the repo, public dashboards or CI logs.
- **Costs: zero out-of-pocket.** The project runs only on AWS Free plan credits. Before anything that may consume credits
  (large queries, new resources), warn me and estimate the cost.
  - Athena bills per TB scanned: Parquet, partitioning and selecting only needed columns; a per-query scan limit on the workgroup.
  - No NAT Gateway (Fargate tasks run in public subnets), log groups with retention, nothing always-on.
  - Budgets exclude credits, otherwise they never fire while credits pay.
- **Least privilege:** each component gets its own IAM role with only the actions it needs, scoped to specific resources.
- No `terraform apply` and no deleting resources without my explicit confirmation.

## Conventions
- Python: type hints, `ruff` for lint and format, `pytest` for tests.
- dbt: `stg_`, `int_`, `fct_`, `dim_` prefixes; one `.yml` per folder with descriptions and tests.
- Commits: Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`...).
- Architecture decisions are recorded as ADRs in `docs/adr/` (English).
