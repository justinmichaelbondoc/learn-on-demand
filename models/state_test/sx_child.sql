-- depends_on: {{ ref('sx_touch') }}
select id, loaded_at from {{ ref('sx_view') }}
