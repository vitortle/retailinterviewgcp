{{ config(materialized='view') }}

with source as (
    select * from {{ ref('inventory_snapshots') }}
),

cleaned as (
    select
        trim(store_id) as store_id,
        trim(sku) as sku,
        date(trim(snapshot_date)) as snapshot_date,
        units_on_hand
    from source
)

select * from cleaned