{% macro st_add_raw_row() %}
  {% set t = target.database ~ '.' ~ target.schema ~ '.st_raw_events' %}
  {% do run_query("create table if not exists " ~ t ~ " (id int, loaded_at timestamp_ntz)") %}
  {% do run_query("insert into " ~ t ~ " select coalesce(max(id), 0) + 1, sysdate() from " ~ t) %}
{% endmacro %}

{% macro sq_noop_update() %}
  {% do run_query('update ' ~ target.database ~ '.' ~ target.schema ~ '.sq_parent set id = id') %}
{% endmacro %}

{% macro sb_noop_update() %}
  {% do run_query('update ' ~ target.database ~ '.' ~ target.schema ~ '.sb_parent set id = id') %}
{% endmacro %}
