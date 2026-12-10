{% macro sz_noop_update() %}
  {% do run_query('update ' ~ target.database ~ '.' ~ target.schema ~ '.sz_parent set id = id') %}
{% endmacro %}
