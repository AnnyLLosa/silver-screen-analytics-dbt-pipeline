{#
  Converts a text amount such as '$200,000,000' into a numeric value.
  Works whether the raw column is text or already numeric. Empty strings become NULL.
  Usage: {{ clean_money('budget') }}
#}
{% macro clean_money(column_name) %}
    cast(
        nullif(replace(replace(trim(cast({{ column_name }} as varchar)), '$', ''), ',', ''), '')
        as numeric(18, 2)
    )
{% endmacro %}
