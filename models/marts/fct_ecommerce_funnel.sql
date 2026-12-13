{{ config(materialized='table') }}

with pdp_views as (
    select
        sku,
        view_date as event_date,
        channel,
        view_count
    from {{ ref('stg_pdp_views') }}
),

add_to_bag as (
    select
        sku,
        event_date,
        channel,
        add_to_bag_count
    from {{ ref('stg_add_to_bag_events') }}
),

sales as (
    select
        li.sku,
        t.transaction_date as event_date,
        'online' as channel,
        sum(li.gross_sales_quantity) as units_sold,
        sum(li.gross_sales_quantity * li.unit_price) as revenue
    from {{ ref('stg_transaction_line_items') }} li
    inner join {{ ref('stg_transactions') }} t
        on li.transaction_id = t.transaction_id
    where li.line_status = 'PROCESSED'
      and t.channel = 'ecommerce'
    group by li.sku, t.transaction_date
),

funnel as (
    select
        coalesce(pv.sku, atb.sku, s.sku) as sku,
        coalesce(pv.event_date, atb.event_date, s.event_date) as event_date,
        coalesce(pv.channel, atb.channel, s.channel) as channel,
        pv.view_count,
        atb.add_to_bag_count,
        s.units_sold,
        s.revenue
    from pdp_views pv
    full outer join add_to_bag atb
        on pv.sku = atb.sku
        and pv.event_date = atb.event_date
        and pv.channel = atb.channel
    full outer join sales s
        on coalesce(pv.sku, atb.sku) = s.sku
        and coalesce(pv.event_date, atb.event_date) = s.event_date
        and coalesce(pv.channel, atb.channel) = s.channel
)

select
    sku,
    event_date,
    channel,
    coalesce(view_count, 0) as view_count,
    coalesce(add_to_bag_count, 0) as add_to_bag_count,
    coalesce(units_sold, 0) as units_sold,
    coalesce(revenue, 0) as revenue,
    case when view_count > 0 then cast(add_to_bag_count as float64) / view_count else 0 end as view_to_bag_rate,
    case when add_to_bag_count > 0 then cast(units_sold as float64) / add_to_bag_count else 0 end as bag_to_purchase_rate,
    case when view_count > 0 then cast(units_sold as float64) / view_count else 0 end as view_to_purchase_rate
from funnel