-- depends_on: {{ ref('su_touch') }}
select id, loaded_at from {{ ref('su_view') }}
