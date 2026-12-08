select id, coef, loaded_at from {{ source('st_x', 'st_x_view_raw') }}
