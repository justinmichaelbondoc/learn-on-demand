select id, loaded_at, '{{ var("st_ext_mode", "a") }}' as mode
from {{ source('st_raw', 'st_raw_events') }}
