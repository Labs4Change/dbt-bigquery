-- ---------------------------------------------------------------------------
-- STAGING · shop.customers — reads from the SNAPSHOT, not the source.
--
-- Customers mutate upstream, so history lives in customer_snapshot (SCD2).
-- This model passes the snapshot metadata through untouched so downstream
-- layers can choose: current state (dbt_valid_to IS NULL) or full history.
--
-- Staging rules applied here:
--   · 1:1 with one upstream relation, no joins, no business logic
--   · light cleaning only: rename, cast, trim, lowercase
--   · IDs and timestamps keep their names (no _pk / _fk / _ts suffixes)
-- ---------------------------------------------------------------------------

WITH

source AS (
    SELECT * FROM {{ ref('customer_snapshot') }}
),

final AS (
    SELECT
        -- Keys
        customer_id,

        -- Dates and timestamps
        signed_up_at,
        updated_at,

        -- Attributes
        LOWER(TRIM(email))       AS email,
        TRIM(full_name)          AS full_name,
        UPPER(country_code)      AS country_code,
        LOWER(tier)              AS tier,

        -- Snapshot metadata — pass through unrenamed
        dbt_valid_from,
        dbt_valid_to,
        dbt_scd_id
    FROM source
)

SELECT * FROM final
