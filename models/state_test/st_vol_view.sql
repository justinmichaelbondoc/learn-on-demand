select id, loaded_at, current_date as as_of from {{ ref('st_parent') }}
