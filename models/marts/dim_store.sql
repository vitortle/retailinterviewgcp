{{ config(materialized='table') }}

with stores as (
    select * from {{ ref('stg_store_locations') }}
)

select
    store_id,
    store_name,
    state,
    region,
    banner
from stores