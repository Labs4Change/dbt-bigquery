-- ---------------------------------------------------------------------------
-- STAGING · shop.orders — append-only EVENT data, read directly (no snapshot).
--
-- In production the source CTE reads source('shop', 'orders') from your
-- ELT tool's raw dataset; the seed keeps this repo runnable on a sandbox.
--
-- limit_data_in_dev keeps development cheap: in the dev target only the last
-- 30 days are scanned; in prd the macro compiles to nothing.
-- ---------------------------------------------------------------------------

WITH

source AS (
    SELECT * FROM {{ ref('raw_shop__orders') }}
    {{ limit_data_in_dev('placed_at', days=3650) }}
),

final AS (
    SELECT
        -- Keys
        order_id,
        customer_id,

        -- Dates and timestamps
        order_date,
        placed_at,
        updated_at,

        -- Attributes
        LOWER(status)            AS status,
        UPPER(currency)          AS currency
    FROM source
)

SELECT * FROM final
