-- ---------------------------------------------------------------------------
-- STAGING · payments.payments — event data from the payment provider.
--
-- Deliberately NOT deduplicated here: staging stays 1:1 with the source,
-- failed attempts included. Choosing "the" payment for an order is business
-- logic, and business logic belongs in the intermediate layer
-- (int_orders__payment_applied).
-- ---------------------------------------------------------------------------

WITH

source AS (
    SELECT * FROM {{ ref('raw_payments__payments') }}
),

final AS (
    SELECT
        -- Keys
        payment_id,
        order_id,

        -- Dates and timestamps
        paid_at,

        -- Attributes
        LOWER(payment_method)    AS payment_method,
        LOWER(payment_status)    AS payment_status,

        -- Metrics
        amount
    FROM source
)

SELECT * FROM final
