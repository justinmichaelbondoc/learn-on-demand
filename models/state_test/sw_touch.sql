{{ config(materialized='table', pre_hook=["call system$wait(10)", "update {{ this.database }}.{{ this.schema }}.sw_parent set id = id"]) }}
-- Changes sw_parent's timestamp a few seconds after sw_parent is built, in the same run.
select count(*) as n from {{ source('st_raw', 'st_raw_events') }}
