{% materialization ctas_standin, adapter='snowflake' %}
  {%- set target_relation = this.incorporate(type='table') -%}
  {% call statement('main') %}
    create or replace table {{ target_relation }} as (select * from ({{ sql }}) s)
  {% endcall %}
  {{ return({'relations': [target_relation]}) }}
{% endmaterialization %}

{% macro sq_noop_update() %}
  {% do run_query('update ' ~ target.database ~ '.' ~ target.schema ~ '.sq_parent set id = id') %}
{% endmacro %}
