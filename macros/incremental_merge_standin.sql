{# A small custom materialization: create the table on the first run, merge on unique_key after that. #}
{% materialization incremental_merge_standin, adapter='snowflake' %}
  {%- set unique_key = config.require('unique_key') -%}
  {%- set target_relation = this.incorporate(type='table') -%}
  {%- set existing_relation = load_relation(this) -%}

  {{ run_hooks(pre_hooks) }}

  {% if existing_relation is none or should_full_refresh() %}
    {% call statement('main') %}
      create or replace table {{ target_relation }} as (select * from ({{ sql }}) s)
    {% endcall %}
  {% else %}
    {%- set cols = adapter.get_columns_in_relation(existing_relation) | map(attribute='name') | list -%}
    {% call statement('main') %}
      merge into {{ target_relation }} d
      using ({{ sql }}) s
      on d.{{ unique_key }} = s.{{ unique_key }}
      when matched then update set
        {% for c in cols %}{{ c }} = s.{{ c }}{% if not loop.last %}, {% endif %}{% endfor %}
      when not matched then insert ({{ cols | join(', ') }})
      values ({% for c in cols %}s.{{ c }}{% if not loop.last %}, {% endif %}{% endfor %})
    {% endcall %}
  {% endif %}

  {{ run_hooks(post_hooks) }}

  {{ return({'relations': [target_relation]}) }}
{% endmaterialization %}
