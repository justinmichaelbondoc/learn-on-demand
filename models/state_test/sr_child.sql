{{ config(materialized='incremental_merge_standin', unique_key='id', meta={'prune_column': 'loaded_at'}) }}
-- depends_on: {{ ref('sr_touch') }}
select id, loaded_at from {{ ref('sr_int') }}
{% if load_relation(this) is not none %}
where loaded_at > (select coalesce(max(loaded_at), '1900-01-01'::timestamp_ntz) from {{ this }})
{% endif %}
