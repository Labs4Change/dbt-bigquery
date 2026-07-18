-- Keep dev cheap: in the dev target, staging models only read the last N
-- days. In UAT/PRD this macro compiles to nothing and full history flows.
--
-- Usage (staging models, right after the source CTE):
--     {{ limit_data_in_dev('order_placed_at', days=30) }}
--
-- Savings are typically 95%+ of bytes scanned during development.
{% macro limit_data_in_dev(column_name, days=30) %}
    {% if target.name == 'dev' %}
        WHERE {{ column_name }} >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL {{ days }} DAY)
    {% endif %}
{% endmacro %}
