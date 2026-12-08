select count(*) as n, max(loaded_at) as latest from {{ source('st_ext', 'st_ext_outside_view') }}
