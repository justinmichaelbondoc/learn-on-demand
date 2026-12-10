{% macro sy_noop_update() %}
  {% do run_query('update ' ~ target.database ~ '.' ~ target.schema ~ '.sy_parent set id = id') %}
{% endmacro %}
