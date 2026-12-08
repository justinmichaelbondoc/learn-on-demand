select id, loaded_at, coef from {{ source('st_x', 'st_x_view_mixed') }}
