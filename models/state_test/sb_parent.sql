{{ config(materialized='table') }}

select id, loaded_at, 'sb' as tag from {{ source('st_raw', 'st_raw_events') }}
