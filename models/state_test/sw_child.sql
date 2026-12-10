-- depends_on: {{ ref('sw_touch') }}
select id, loaded_at from {{ ref('sw_view') }}
