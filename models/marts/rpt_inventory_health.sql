{{ config(materialized='table') }}

with inventory as (
    select * from {{ ref('fct_inventory_daily') }}
),

sales as (
    select
        store_id,
        sku,
        transaction_date,
        sum(gross_sales_quantity) as daily_units_sold
    from {{ ref('fct_sales') }}
    where line_status = 'PROCESSED'
    group by store_id, sku, transaction_date
),

inventory_health as (
    select
        i.store_id,
        i.store_name,
        i.state,
        i.region,
        i.banner,
        i.sku,
        i.product_name,
        i.department,
        i.colour,
        i.size,
        i.collection,
        i.snapshot_date,
        i.units_on_hand,
        coalesce(s.daily_units_sold, 0) as daily_units_sold,
        case 
            when coalesce(s.daily_units_sold, 0) > 0 
            then cast(i.units_on_hand as float64) / s.daily_units_sold 
            else null 
        end as days_of_supply,
        case 
            when i.units_on_hand = 0 then 'OUT_OF_STOCK'
            when coalesce(s.daily_units_sold, 0) > 0 and cast(i.units_on_hand as float64) / s.daily_units_sold <= 7 then 'LOW_STOCK'
            when coalesce(s.daily_units_sold, 0) > 0 and cast(i.units_on_hand as float64) / s.daily_units_sold <= 14 then 'MEDIUM_STOCK'
            else 'HEALTHY'
        end as stock_status
    from inventory i
    left join sales s
        on i.store_id = s.store_id
        and i.sku = s.sku
        and i.snapshot_date = s.transaction_date
)

select * from inventory_health