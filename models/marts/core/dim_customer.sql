-- ---------------------------------------------------------------------------
-- MART · dim_customer — CURRENT state of each customer (SCD Type 1 view of
-- the SCD2 snapshot: WHERE dbt_valid_to IS NULL keeps only the live version).
-- Full history lives in dim_customer_history.
--
-- Materialization: table (layer default), clustered on the join key most
-- BI queries filter by. Small table — partitioning would add nothing.
-- ---------------------------------------------------------------------------

{{
    config(
        cluster_by=['customer_id'],
        tags=['dimension']
    )
}}

WITH

customers AS (
    SELECT * FROM {{ ref('stg_shop__customers') }}
    -- Current version only; history is dim_customer_history's job
    WHERE dbt_valid_to IS NULL
),

order_history AS (
    SELECT * FROM {{ ref('int_customers__order_history') }}
),

final AS (
    SELECT
        -- Keys
        customers.customer_id,

        -- Dates and timestamps
        customers.signed_up_at,
        order_history.first_order_date,
        order_history.latest_order_date,

        -- Attributes (alphabetical)
        customers.country_code,
        customers.email,
        customers.full_name,
        order_history.lifetime_orders > 1 AS is_repeat_customer,
        customers.tier,

        -- Metrics (COALESCE: customers with no orders yet must read 0, not NULL)
        COALESCE(order_history.lifetime_completed_orders, 0) AS lifetime_completed_orders,
        COALESCE(order_history.lifetime_orders, 0)           AS lifetime_orders,
        COALESCE(order_history.lifetime_revenue, 0)          AS lifetime_revenue,

        -- Metadata
        CURRENT_TIMESTAMP()      AS dbt_updated_at
    FROM customers
    LEFT JOIN order_history
        ON customers.customer_id = order_history.customer_id
)

SELECT * FROM final
