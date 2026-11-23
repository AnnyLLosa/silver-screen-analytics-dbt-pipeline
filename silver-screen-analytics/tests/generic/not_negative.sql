{# Fails for every row where the column is negative. NULLs are ignored (use not_null for that). #}
{% test not_negative(model, column_name) %}

select *
from {{ model }}
where {{ column_name }} < 0

{% endtest %}
