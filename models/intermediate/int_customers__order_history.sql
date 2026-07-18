-- ---------------------------------------------------------------------------
-- INTERMEDIATE · one row per customer with lifetime order behavior.
-- Aggregates the order grain up to customer grain, ready for dim_customer.
-- ---------------------------------------------------------------------------

WITH

orders AS (
    SELECT * FROM {{ ref('int_orders__payment_applied') }}
),

final AS (
    SELECT
        -- Keys
        customer_id,

        -- Dates and timestamps
        MIN(order_date)          AS first_order_date,
        MAX(order_date)          AS latest_order_date,

        -- Metrics
        COUNT(*)                 AS lifetime_orders,
        COUNTIF(status = 'complete') AS lifetime_completed_orders,
        SUM(order_total)         AS lifetime_revenue
    FROM orders
    GROUP BY customer_id
)

SELECT * FROM final
