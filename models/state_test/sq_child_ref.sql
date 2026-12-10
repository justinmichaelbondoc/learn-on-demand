select id, loaded_at, tag, 1 as direct from {{ ref('sq_parent') }}
