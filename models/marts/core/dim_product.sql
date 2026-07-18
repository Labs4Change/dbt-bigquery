-- MART · dim_product — small reference dimension. Table materialization,
-- no partitioning/clustering needed at this size.

{{
    config(
        tags=['dimension']
    )
}}

WITH

products AS (
    SELECT * FROM {{ ref('stg_shop__products') }}
),

final AS (
    SELECT
        -- Keys
        product_id,

        -- Attributes
        category,
        product_name,

        -- Metrics
        list_price,

        -- Metadata
        CURRENT_TIMESTAMP()      AS dbt_updated_at
    FROM products
)

SELECT * FROM final
