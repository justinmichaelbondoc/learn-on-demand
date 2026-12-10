{{ config(materialized='incremental_merge_standin', unique_key='id') }}
select id, loaded_at from {{ source('st_raw', 'st_raw_events') }}
{% if load_relation(this) is not none %}
where loaded_at > (select coalesce(max(loaded_at), '1900-01-01'::timestamp_ntz) from {{ this }})
{% endif %}
