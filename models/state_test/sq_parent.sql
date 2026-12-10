{{ config(materialized='ctas_standin') }}

select id, loaded_at, 'sq' as tag from {{ source('st_raw', 'st_raw_events') }}
