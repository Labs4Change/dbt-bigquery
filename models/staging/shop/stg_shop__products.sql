-- STAGING · shop.products — small reference table, light cleaning only.

WITH

source AS (
    SELECT * FROM {{ ref('raw_shop__products') }}
),

final AS (
    SELECT
        -- Keys
        product_id,

        -- Attributes
        TRIM(product_name)       AS product_name,
        LOWER(category)          AS category,

        -- Metrics
        list_price
    FROM source
)

SELECT * FROM final
