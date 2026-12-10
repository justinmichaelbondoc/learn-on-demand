{% materialization incremental_merge_standin, adapter='snowflake' %}
  {%- set unique_key = config.require('unique_key') -%}
  {%- set prune_col = config.get('meta', {}).get('prune_column') -%}
  {%- set touch_after = config.get('meta', {}).get('touch_after') -%}
  {%- set target_relation = this.incorporate(type='table') -%}
  {%- set existing_relation = load_relation(this) -%}

  {{ run_hooks(pre_hooks) }}

  {% if existing_relation is none or should_full_refresh() %}
    {% call statement('main') %}
      create or replace table {{ target_relation }} as (select * from ({{ sql }}) s)
    {% endcall %}
  {% else %}
    {%- set cols = adapter.get_columns_in_relation(existing_relation) | map(attribute='name') | list -%}
    {% set on_parts = ['d.' ~ unique_key ~ ' = s.' ~ unique_key] %}
    {% if prune_col %}
      {% set src = make_temp_relation(this, '__src') %}
      {% call statement('create_source_temp') %}
        create or replace temporary table {{ src }} as ({{ sql }})
      {% endcall %}
      {% set mm = run_query("select coalesce(min(" ~ prune_col ~ ")::date, '1900-01-01')::date, coalesce(dateadd(day, 1, max(" ~ prune_col ~ ")::date), '2099-12-31')::date from " ~ src) %}
      {% do on_parts.append("d." ~ prune_col ~ " >= dateadd(day, -1, '" ~ mm.rows[0][0] ~ "'::date)") %}
      {% do on_parts.append("d." ~ prune_col ~ " <= '" ~ mm.rows[0][1] ~ "'::date") %}
      {% set source_sql = 'select * from ' ~ src %}
    {% else %}
      {% set source_sql = sql %}
    {% endif %}
    {% call statement('main') %}
      merge into {{ target_relation }} d
      using ({{ source_sql }}) s
      on {{ on_parts | join(' and ') }}
      when matched then update set
        {% for c in cols %}{{ c }} = s.{{ c }}{% if not loop.last %}, {% endif %}{% endfor %}
      when not matched then insert ({{ cols | join(', ') }})
      values ({% for c in cols %}s.{{ c }}{% if not loop.last %}, {% endif %}{% endfor %})
    {% endcall %}
    {% if touch_after %}
      {% call statement('touch_after') %}
        update {{ target_relation }} set {{ unique_key }} = {{ unique_key }}
      {% endcall %}
    {% endif %}
  {% endif %}

  {{ run_hooks(post_hooks) }}

  {{ return({'relations': [target_relation]}) }}
{% endmaterialization %}
