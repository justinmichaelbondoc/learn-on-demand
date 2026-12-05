select id, loaded_at, sysdate() as built_at from {{ source('st_raw', 'st_raw_events') }}
