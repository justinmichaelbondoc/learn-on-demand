{% macro st_create_x_objects() %}
  {% set s = target.database ~ '.' ~ target.schema ~ '_ext' %}
  {% set base = target.database ~ '.' ~ target.schema ~ '.st_ext_base' %}
  {% do run_query("create schema if not exists " ~ s) %}
  {% do run_query("create table if not exists " ~ s ~ ".st_x_coefs (id int, coef float, loaded_at timestamp_ntz)") %}
  {% do run_query("insert into " ~ s ~ ".st_x_coefs select 1, 1.0, sysdate() where not exists (select 1 from " ~ s ~ ".st_x_coefs)") %}
  {% do run_query("create view if not exists " ~ s ~ ".st_x_view_raw as select id, coef, loaded_at from " ~ s ~ ".st_x_coefs") %}
  {% do run_query("create view if not exists " ~ s ~ ".st_x_view_mixed as select b.id, b.loaded_at, c.coef from " ~ base ~ " b left join " ~ s ~ ".st_x_coefs c on c.id = 1") %}
{% endmacro %}

{% macro st_x_add_coef() %}
  {% set s = target.database ~ '.' ~ target.schema ~ '_ext' %}
  {% do run_query("insert into " ~ s ~ ".st_x_coefs select coalesce(max(id), 0) + 1, 1.0, sysdate() from " ~ s ~ ".st_x_coefs") %}
{% endmacro %}
