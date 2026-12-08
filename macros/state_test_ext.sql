{% macro st_create_ext_view() %}
  {% set v = target.database ~ '.' ~ target.schema ~ '.st_ext_outside_view' %}
  {% set t = target.database ~ '.' ~ target.schema ~ '.st_ext_base' %}
  {% do run_query("create view if not exists " ~ v ~ " as select id, loaded_at, mode from " ~ t) %}
{% endmacro %}
