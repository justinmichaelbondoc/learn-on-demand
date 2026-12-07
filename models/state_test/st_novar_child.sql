select count(*) as n, max(loaded_at) as latest from {{ ref('st_novar_parent') }}
