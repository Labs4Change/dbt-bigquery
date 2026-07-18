-- ---------------------------------------------------------------------------
-- REPORTING · rpt_finance__daily_revenue — grain: one row per day.
--
-- The optional reporting layer: department-specific pre-aggregation on top
-- of core marts, for BI tools that shouldn't aggregate 10M fact rows on
-- every dashboard load. Only add this layer when a real consumer needs it —
-- if the BI tool aggregates fine on the fly, query the fact directly.
--
-- SAFE_DIVIDE everywhere a denominator can be zero: a day of only-cancelled
-- orders must produce NULL, not a division error that kills the dashboard.
-- ---------------------------------------------------------------------------

{{
    config(
        materialized='view',
        tags=['reporting']
    )
}}

WITH

orders AS (
    SELECT * FROM {{ ref('fct_orders') }}
),

final AS (
    SELECT
        -- Keys
        order_date,

        -- Metrics
        COUNT(*)                                          AS order_count,
        COUNTIF(status = 'complete')                      AS completed_order_count,
        SUM(IF(is_paid, order_total, 0))                  AS paid_revenue,
        SAFE_DIVIDE(
            SUM(IF(is_paid, order_total, 0)),
            COUNTIF(is_paid)
        )                                                 AS avg_paid_order_value,
        SAFE_DIVIDE(COUNTIF(status = 'complete'), COUNT(*)) AS completion_rate
    FROM orders
    GROUP BY order_date
)

SELECT * FROM final
