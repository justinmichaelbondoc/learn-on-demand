select count(*) as n, max(loaded_at) as latest from {{ ref('st_vol_view_evs') }}
