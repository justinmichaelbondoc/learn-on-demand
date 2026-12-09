{{ config(materialized='incremental', unique_key='id') }}
select id, loaded_at from {{ ref('sc_int_det') }}
{% if is_incremental() %}
where loaded_at > (select coalesce(max(loaded_at), '1900-01-01'::timestamp_ntz) from {{ this }})
{% endif %}
