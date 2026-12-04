select count(*) as n, max(loaded_at) as latest from {{ source('st_raw', 'st_outside_view') }}
