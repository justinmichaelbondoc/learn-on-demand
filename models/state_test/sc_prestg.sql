select id, loaded_at from {{ source('st_raw', 'st_raw_events') }}
