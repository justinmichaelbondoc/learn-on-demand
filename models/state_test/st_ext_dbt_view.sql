select id, loaded_at from {{ source('st_ext', 'st_ext_outside_view') }}
