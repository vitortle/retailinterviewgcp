{{ config(materialized='table') }}

with sales as (
    select * from {{ ref('fct_sales') }}
),

store_performance as (
    select
        store_id,
        store_name,
        state,
        region,
        banner,
        transaction_date,
        channel,
        count(distinct transaction_id) as transaction_count,
        sum(gross_sales_quantity) as total_units_sold,
        sum(gross_revenue) as total_revenue,
        avg(gross_revenue) as avg_transaction_value,
        count(distinct sku) as unique_products_sold
    from sales
    where line_status = 'PROCESSED'
    group by store_id, store_name, state, region, banner, transaction_date, channel
)

select * from store_performance