-- STAGING · shop.order_items — event data, 1:1 with the source table.
-- Line-level amounts are computed once, here, so every downstream layer
-- agrees on what an item is worth.

WITH

source AS (
    SELECT * FROM {{ ref('raw_shop__order_items') }}
),

final AS (
    SELECT
        -- Keys
        order_item_id,
        order_id,
        product_id,

        -- Metrics
        quantity,
        unit_price,
        quantity * unit_price    AS line_amount
    FROM source
)

SELECT * FROM final
