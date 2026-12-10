select id, loaded_at, tag from {{ ref('sq_parent') }}
