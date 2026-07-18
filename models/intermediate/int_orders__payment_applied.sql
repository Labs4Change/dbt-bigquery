-- ---------------------------------------------------------------------------
-- INTERMEDIATE · one row per order, enriched with its effective payment.
--
-- The payments source contains failed attempts and (rarely) retries. The
-- grain guard: dedupe payments to the latest SUCCESSFUL attempt per order
-- BEFORE joining. Join first, dedupe later — and "one row per order" quietly
-- becomes 1.2 rows per order and every downstream SUM inflates.
-- ---------------------------------------------------------------------------

WITH

orders AS (
    SELECT * FROM {{ ref('stg_shop__orders') }}
),

payments AS (
    SELECT * FROM {{ ref('stg_payments__payments') }}
),

item_totals AS (
    SELECT * FROM {{ ref('int_orders__items_aggregated') }}
),

-- Grain guard: exactly one successful payment per order survives.
latest_successful_payment AS (
    SELECT *
    FROM payments
    WHERE payment_status = 'succeeded'
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY paid_at DESC
    ) = 1
),

final AS (
    SELECT
        -- Keys
        orders.order_id,
        orders.customer_id,
        latest_successful_payment.payment_id,

        -- Dates and timestamps
        orders.order_date,
        orders.placed_at,
        latest_successful_payment.paid_at,

        -- Attributes
        orders.currency,
        orders.status,
        latest_successful_payment.payment_method,
        latest_successful_payment.payment_id IS NOT NULL AS is_paid,

        -- Metrics (COALESCE: unpaid/pending orders would otherwise carry
        -- NULLs into dashboards and break SUM/AVG)
        COALESCE(item_totals.item_count, 0)  AS item_count,
        COALESCE(item_totals.unit_count, 0)  AS unit_count,
        COALESCE(item_totals.order_total, 0) AS order_total
    FROM orders
    LEFT JOIN item_totals
        ON orders.order_id = item_totals.order_id
    LEFT JOIN latest_successful_payment
        ON orders.order_id = latest_successful_payment.order_id
)

SELECT * FROM final
