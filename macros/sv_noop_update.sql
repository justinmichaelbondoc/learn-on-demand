{% macro sv_noop_update() %}
  {% do run_query('update ' ~ target.database ~ '.' ~ target.schema ~ '.sv_parent set id = id') %}
{% endmacro %}
