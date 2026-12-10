{{ config(materialized='table', pre_hook=["call system$wait(10)", "update {{ this.database }}.{{ this.schema }}.su_parent set id = id"]) }}
-- Changes su_parent's timestamp a few seconds after su_parent is built, in the same run.
select count(*) as n, max(id) as max_id from {{ source('st_raw', 'st_raw_events') }}
