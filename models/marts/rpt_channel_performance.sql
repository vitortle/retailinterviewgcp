{{ config(materialized='table') }}

with sales as (
    select * from {{ ref('fct_sales') }}
),

funnel as (
    select * from {{ ref('fct_ecommerce_funnel') }}
),

channel_performance as (
    select
        s.channel,
        s.transaction_date,
        count(distinct s.transaction_id) as transaction_count,
        sum(s.gross_sales_quantity) as total_units_sold,
        sum(s.gross_revenue) as total_revenue,
        avg(s.gross_revenue) as avg_transaction_value,
        count(distinct s.sku) as unique_products_sold,
        sum(f.view_count) as total_views,
        sum(f.add_to_bag_count) as total_add_to_bag,
        sum(f.units_sold) as ecommerce_units_sold,
        sum(f.revenue) as ecommerce_revenue,
        case when sum(f.view_count) > 0 then cast(sum(f.add_to_bag_count) as float64) / sum(f.view_count) else 0 end as view_to_bag_rate,
        case when sum(f.add_to_bag_count) > 0 then cast(sum(f.units_sold) as float64) / sum(f.add_to_bag_count) else 0 end as bag_to_purchase_rate
    from sales s
    left join funnel f
        on s.channel = f.channel
        and s.transaction_date = f.event_date
    where s.line_status = 'PROCESSED'
    group by s.channel, s.transaction_date
)

select * from channel_performance