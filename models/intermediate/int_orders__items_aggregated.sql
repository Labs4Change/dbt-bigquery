-- ---------------------------------------------------------------------------
-- INTERMEDIATE · one row per order with item totals.
--
-- Pattern: AGGREGATE EARLY. Items collapse to order grain here, BEFORE any
-- join happens downstream. Joining items directly onto orders and summing
-- afterwards is the classic fanout mistake — totals silently multiply.
--
-- Materialized ephemeral (layer default): compiled into downstream queries,
-- never stored.
-- ---------------------------------------------------------------------------

WITH

order_items AS (
    SELECT * FROM {{ ref('stg_shop__order_items') }}
),

final AS (
    SELECT
        -- Keys
        order_id,

        -- Metrics
        COUNT(*)                 AS item_count,
        SUM(quantity)            AS unit_count,
        SUM(line_amount)         AS order_total
    FROM order_items
    GROUP BY order_id
)

SELECT * FROM final
