-- ---------------------------------------------------------------------------
-- WHY THIS EXISTS
-- Customers are a MUTABLE entity: the source system updates rows in place
-- (tier upgrades, email changes) and only ever ships current state. If
-- staging read the source directly, every refresh would silently overwrite
-- history. The snapshot captures each version as it happens (SCD Type 2),
-- adding dbt_valid_from / dbt_valid_to / dbt_scd_id.
--
-- Append-only EVENT tables (orders, payments) are NOT snapshotted — staging
-- reads those directly.
--
-- strategy='timestamp' is preferred whenever the source has a reliable
-- updated_at. Fall back to strategy='check' only when it doesn't.
-- ---------------------------------------------------------------------------
{% snapshot customer_snapshot %}

{{
    config(
        unique_key='customer_id',
        strategy='timestamp',
        updated_at='updated_at',
    )
}}

-- In production this reads from your ELT-loaded source:
--   SELECT * FROM source('shop', 'customers')
-- Here it reads the seed so the whole project runs on a BigQuery sandbox.
SELECT * FROM {{ ref('raw_shop__customers') }}

{% endsnapshot %}
