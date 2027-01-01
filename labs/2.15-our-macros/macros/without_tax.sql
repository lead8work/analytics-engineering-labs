{% macro without_tax(column, rate=0.21) %}
    round({{ column }} / (1 + {{ rate }}), 2)
{% endmacro %}
