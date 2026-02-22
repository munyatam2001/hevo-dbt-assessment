{{ config(materialized='table') }}

with customers as (
    select
        id as customer_id,
        first_name,
        last_name
    from {{ source('raw', 'RAW_CUSTOMERS') }}
),

orders as (
    select
        id as order_id,
        user_id,
        order_date,
        status
    from {{ source('raw', 'RAW_ORDERS') }}
),

payments as (
    select
        order_id,
        amount
    from {{ source('raw', 'RAW_PAYMENTS') }}
),

order_summary as (
    select
        user_id,
        min(order_date)  as first_order,
        max(order_date)  as most_recent_order,
        count(order_id)  as number_of_orders
    from orders
    group by user_id
),

payment_summary as (
    select
        o.user_id,
        sum(p.amount) as customer_lifetime_value
    from payments p
    join orders o on p.order_id = o.order_id
    group by o.user_id
),

final as (
    select
        c.customer_id,
        c.first_name,
        c.last_name,
        os.first_order,
        os.most_recent_order,
        os.number_of_orders,
        ps.customer_lifetime_value
    from customers c
    left join order_summary os on c.customer_id = os.user_id
    left join payment_summary ps on c.customer_id = ps.user_id
)

select * from final
