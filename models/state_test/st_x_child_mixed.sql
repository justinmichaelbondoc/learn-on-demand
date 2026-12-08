select count(*) as n, max(loaded_at) as latest from {{ ref('st_x_dbt_view_mixed') }}
