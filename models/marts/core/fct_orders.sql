-- ---------------------------------------------------------------------------
-- MART · fct_orders — grain: ONE ROW PER ORDER.
--
-- The showcase incremental model:
--   · incremental_strategy='insert_overwrite' — BigQuery's recommended
--     strategy for partitioned facts: affected partitions are dropped and
--     rewritten atomically. No duplicates possible, no full-table merge cost.
--   · partition_by order_date — queries filtering a date range scan only
--     those partitions (typically 90%+ cost reduction).
--   · cluster_by customer_id, status — co-locates rows for the most common
--     filters/joins; most selective column first, up to 4.
--   · The incremental filter MUST reference the partition key. A 3-day
--     lookback reprocesses recent partitions to absorb late-arriving data.
--
-- At sandbox scale this is over-engineering — deliberately. It exists to
-- show the production pattern for facts of 10M+ rows.
-- ---------------------------------------------------------------------------

{{
    config(
        materialized='incremental',
        incremental_strategy='insert_overwrite',
        partition_by={'field': 'order_date', 'data_type': 'date'},
        cluster_by=['customer_id', 'status'],
        tags=['fact']
    )
}}

WITH

orders AS (
    SELECT * FROM {{ ref('int_orders__payment_applied') }}

    {% if is_incremental() %}
    -- Filter on the PARTITION KEY so insert_overwrite knows which partitions
    -- to replace. Late-arriving orders inside the lookback self-heal.
    WHERE order_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 3 DAY)
    {% endif %}
),

final AS (
    SELECT
        -- Keys
        order_id,
        customer_id,
        payment_id,

        -- Dates and timestamps
        order_date,
        placed_at,
        paid_at,

        -- Attributes (alphabetical)
        currency,
        is_paid,
        payment_method,
        status,

        -- Metrics (alphabetical)
        item_count,
        order_total,
        unit_count,

        -- Metadata
        CURRENT_TIMESTAMP()      AS dbt_updated_at
    FROM orders
)

SELECT * FROM final
