# dbt + BigQuery — a production-grade example project

A complete, runnable dbt project on BigQuery, built the way we build client data platforms at [Labs4Change](https://labs4change.com): layered Kimball-hybrid architecture, SCD2 snapshots for mutable entities, cost-optimized materializations, grain-guarded joins, and 100%-documented marts.

It runs end-to-end on a **free BigQuery sandbox** — seeds emulate the raw layer, so there's nothing to provision beyond a GCP project.

> **Want a platform built like this on your data?**
> This is the reference architecture we implement for clients — different sources (NetSuite, Salesforce, Stripe, HubSpot, application databases), same discipline.
> **[Book a free strategy call →](https://labs4change.com/contact)**

## Architecture

```
┌────────────┐
│  Raw layer │  seeds/ here; your ELT tool (Fivetran, Airbyte, …) in production
└─────┬──────┘
      ├──────────────────────────────┐
      │ append-only EVENTS           │ mutable ENTITIES
      │ (orders, items, payments)    │ (customers)
      │                              ▼
      │                    ┌──────────────────┐
      │                    │    Snapshots     │  SCD2 history capture
      │                    │ customer_snapshot│  (timestamp strategy)
      │                    └────────┬─────────┘
      ▼                             ▼
┌──────────────────────────────────────────────┐
│ Staging · views · stg_{source}__{table}      │  1:1, light cleaning only
└─────┬────────────────────────────────────────┘
      ▼
┌──────────────────────────────────────────────┐
│ Intermediate · ephemeral · int_{entity}__{…} │  business logic, grain guards
└─────┬────────────────────────────────────────┘
      ▼
┌──────────────────────────────────────────────┐
│ Marts / core · tables · dim_* + fct_*        │  star schema, 100% documented
└─────┬────────────────────────────────────────┘
      ▼ (optional)
┌──────────────────────────────────────────────┐
│ Marts / reporting · rpt_{dept}__{name}       │  pre-aggregations for BI
└──────────────────────────────────────────────┘
```

## What each file demonstrates

| File | Pattern |
|---|---|
| `snapshots/customer_snapshot.sql` | Why mutable entities are snapshotted before staging (SCD2, timestamp strategy) |
| `models/staging/shop/stg_shop__customers.sql` | Staging from a snapshot; passing `dbt_valid_*` through |
| `models/staging/shop/stg_shop__orders.sql` | Staging an append-only event source; `limit_data_in_dev` cost macro |
| `models/staging/payments/stg_payments__payments.sql` | Why staging does NOT dedupe — that's business logic |
| `models/intermediate/int_orders__items_aggregated.sql` | **Aggregate before join** — the fanout killer |
| `models/intermediate/int_orders__payment_applied.sql` | **Grain-guarded join** — dedupe to latest successful payment first; `COALESCE` on LEFT-JOIN metrics |
| `models/marts/core/dim_customer.sql` | Current-state dimension (SCD1 view over SCD2 history) |
| `models/marts/core/dim_customer_history.sql` | Full SCD2 dimension for point-in-time joins |
| `models/marts/core/fct_orders.sql` | **Incremental + `insert_overwrite` + partition + cluster** — the BigQuery large-fact pattern |
| `models/marts/reporting/rpt_finance__daily_revenue.sql` | Optional reporting layer; `SAFE_DIVIDE` everywhere |
| `macros/limit_data_in_dev.sql` | 95%+ dev cost reduction |
| `models/marts/core/_core__models.yml` | 100% documentation, grain statements, PK/FK/enum tests |
| `AGENTS.md` + `.claude/skills/` | The repo is built to be extended by AI agents safely |

## Quickstart

```bash
# 1. Prereqs: a GCP project (free sandbox works) + dbt
pip install dbt-bigquery

# 2. Authenticate (no service-account keys needed for dev)
gcloud auth application-default login

# 3. Configure
cp profiles.yml.example ~/.dbt/profiles.yml   # then set your project id

# 4. Run everything: seeds → snapshot → models → tests
dbt deps
dbt build

# 5. Browse the documented lineage
dbt docs generate && dbt docs serve
```

`dbt build` runs ~40 assets: 5 seeds, 1 snapshot, 11 models, and the full test suite (unique/not_null primary keys, relationships on every mart FK, accepted_values on every enum).

## The conventions in 30 seconds

- **Naming:** `stg_{source}__{table}` · `int_{entity}__{description}` · `dim_{entity}` (singular) · `fct_{process}` · `rpt_{dept}__{name}`. IDs and timestamps keep their names — no `_pk`/`_fk`/`_ts` suffixes.
- **Every model:** refs in named CTEs at the top → one logical step per CTE → mandatory `final` CTE. ALL CAPS keywords, explicit joins, field order keys → dates → attributes → metrics → metadata.
- **Cost:** views in staging, ephemeral intermediates, partitioned+clustered incremental facts, `limit_data_in_dev` in development, `priority: batch` in production.
- **Correctness:** aggregate before joins, dedupe before joins, `COALESCE` LEFT-JOIN metrics, `SAFE_DIVIDE` always, grain documented and tested on every model.

The full rulebook lives in [AGENTS.md](AGENTS.md) — written so an AI agent (or a new hire) can extend the project without breaking its discipline.

## Built for AI-assisted development

Every model carries comments explaining *why*, not what. `AGENTS.md` encodes the conventions as hard rules, and `.claude/skills/` ships commit and PR workflows. Point Claude Code (or any agent) at this repo and it will produce models that match the house style — that's the point.

---

## About Labs4Change

We design and ship dbt + BigQuery data platforms, Looker/LookML implementations, and Looker-to-Omni migrations. 16,000+ engineers trained on this stack.

**Like what you see?** This repo is the pattern, your sources are the variables.
**[Book a free strategy call →](https://labs4change.com/contact)** · [labs4change.com](https://labs4change.com) · [More resources](https://labs4change.com/templates)

License: MIT
