-- ---------------------------------------------------------------------------
-- MART · dim_customer_history — full SCD Type 2 history, one row per customer
-- VERSION. Answers "what tier was this customer in when they ordered in May?"
-- Point-in-time joins use: valid_from <= event_time < COALESCE(valid_to, now).
-- ---------------------------------------------------------------------------

{{
    config(
        cluster_by=['customer_id'],
        tags=['dimension']
    )
}}

WITH

customer_versions AS (
    SELECT * FROM {{ ref('stg_shop__customers') }}
),

final AS (
    SELECT
        -- Keys (surrogate key: one per version, since customer_id repeats)
        dbt_scd_id               AS customer_version_id,
        customer_id,

        -- Dates and timestamps
        dbt_valid_from           AS valid_from,
        dbt_valid_to             AS valid_to,
        signed_up_at,

        -- Attributes
        country_code,
        email,
        full_name,
        dbt_valid_to IS NULL     AS is_current_version,
        tier,

        -- Metadata
        CURRENT_TIMESTAMP()      AS dbt_updated_at
    FROM customer_versions
)

SELECT * FROM final
