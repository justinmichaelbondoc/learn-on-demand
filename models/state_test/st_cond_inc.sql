{{ config(materialized='incremental', unique_key='id', incremental_strategy='delete+insert') }}
select id, loaded_at from {{ ref('st_cond_view') }}
