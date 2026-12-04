{% macro st_add_raw_row() %}
  {% set t = target.database ~ '.' ~ target.schema ~ '.st_raw_events' %}
  {% do run_query("create table if not exists " ~ t ~ " (id int, loaded_at timestamp_ntz)") %}
  {% do run_query("insert into " ~ t ~ " select coalesce(max(id), 0) + 1, sysdate() from " ~ t) %}
{% endmacro %}

{% macro st_touch_parent() %}
  {% set t = target.database ~ '.' ~ target.schema ~ '.st_parent' %}
  {% do run_query("insert into " ~ t ~ " select -1, sysdate()") %}
{% endmacro %}

{% macro st_create_outside_view() %}
  {% set v = target.database ~ '.' ~ target.schema ~ '.st_outside_view' %}
  {% set t = target.database ~ '.' ~ target.schema ~ '.st_parent' %}
  {% do run_query("create view if not exists " ~ v ~ " as select id, loaded_at from " ~ t) %}
{% endmacro %}
