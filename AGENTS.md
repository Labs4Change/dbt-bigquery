# Agent Guide

This repo is written to be extended by AI coding agents as much as by humans. Read this before generating or modifying any model.

## Non-negotiable conventions

**Layer boundaries (one-way dependency flow):**
`seeds/sources → snapshots → staging → intermediate → marts (core → reporting)`

- Only staging models read raw data. Everything else uses `ref()` on models.
- Mutable entities (customers) flow through `snapshots/` first; staging reads `ref('<entity>_snapshot')`, never the raw table. Append-only events (orders, payments) skip snapshots.
- Intermediate models are never exposed to BI and never read raw data.
- BI tools query marts only.

**Naming:**

| Object | Pattern | Example |
|---|---|---|
| Staging | `stg_{source}__{table}` | `stg_shop__orders` |
| Intermediate | `int_{entity}__{description}` | `int_orders__payment_applied` |
| Dimension | `dim_{entity}` (singular) | `dim_customer` |
| Fact | `fct_{process}` | `fct_orders` |
| Reporting | `rpt_{dept}__{name}` | `rpt_finance__daily_revenue` |

IDs stay as-is (`customer_id`, no `_pk`/`_fk`). Timestamps stay as-is (`created_at`, no `_ts`). Booleans get `is_`/`has_`.

**SQL shape (every model):**

1. `WITH` block at the top; every `ref()` in its own source CTE with a descriptive name (no `s_` prefixes, no initialisms).
2. One CTE = one logical unit of work.
3. Mandatory `final` CTE; model ends with `SELECT * FROM final`.
4. ALL CAPS SQL keywords, 4-space indent, explicit `LEFT JOIN`/`INNER JOIN`.
5. Field order in every SELECT: keys → dates/timestamps → attributes (alphabetical) → metrics (alphabetical) → metadata.
6. Comments explain WHY, not what.

**Correctness patterns:**

- Aggregate BEFORE joins (see `int_orders__items_aggregated`). Never join line-level data onto a coarser grain and sum afterwards.
- Dedupe to the intended grain BEFORE joins (see `latest_successful_payment` in `int_orders__payment_applied`).
- `COALESCE(metric, 0)` on every metric coming through a LEFT JOIN.
- `SAFE_DIVIDE` for every division. Never `/`.
- Timestamp comparisons on raw timestamp columns.

**Materializations:**

- staging = view, intermediate = ephemeral, marts = table (layer defaults in `dbt_project.yml`).
- Large facts = `incremental` + `insert_overwrite` + `partition_by` date + `cluster_by` filter columns; the incremental filter must reference the partition key (see `fct_orders`).

## Definition of done for any model change

1. `dbt parse` passes.
2. Model has a yml entry: grain stated in the description, primary key tested `unique` + `not_null`, foreign keys in marts get `relationships` tests, enums get `accepted_values`.
3. Marts: 100% column documentation.
4. `dbt build --select <model>+` passes (model AND downstream).
5. New joins verified against row counts — declare fanout impossible, don't assume it.

## Skills

`.claude/skills/` ships `commit-workflow` and `pr-workflow` for git hygiene. Use them when committing or opening PRs.
