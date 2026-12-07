{{ config(materialized='view') }}
select id, loaded_at
from {{ source('st_raw', 'st_raw_events') }}
where true
{% if is_incremental() %}
    and loaded_at > date_trunc('MONTH', dateadd(month, -1, current_date))
{% endif %}
