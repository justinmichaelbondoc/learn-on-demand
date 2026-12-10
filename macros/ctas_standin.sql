{% materialization ctas_standin, adapter='snowflake' %}
  {%- set target_relation = this.incorporate(type='table') -%}
  {% call statement('main') %}
    create or replace table {{ target_relation }} as (select * from ({{ sql }}) s)
  {% endcall %}
  {{ return({'relations': [target_relation]}) }}
{% endmaterialization %}
