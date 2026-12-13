{{ config(materialized='table') }}

with inventory as (
    select * from {{ ref('stg_inventory_snapshots') }}
),

products as (
    select * from {{ ref('stg_product_attributes') }}
),

stores as (
    select * from {{ ref('stg_store_locations') }}
),

inventory_daily as (
    select
        i.store_id,
        s.store_name,
        s.state,
        s.region,
        s.banner,
        i.sku,
        p.product_name,
        p.department,
        p.colour,
        p.size,
        p.collection,
        i.snapshot_date,
        i.units_on_hand
    from inventory i
    left join products p
        on i.sku = p.sku
    left join stores s
        on i.store_id = s.store_id
)

select * from inventory_daily