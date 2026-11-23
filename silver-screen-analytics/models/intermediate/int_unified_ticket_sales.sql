-- Unifies the three theaters into one monthly grain: month x movie x location.
with

-- NJ_001: aggregate individual transactions by month and movie
nj_001_monthly as (
    select
        date_trunc('month', cast(timestamp as date)) as month,
        movie_id,
        'NJ_001' as location,
        sum(ticket_amount)      as tickets_sold,
        sum(transaction_total)  as revenue
    from {{ ref('stg_nj001') }}
    group by 1, 2
),

-- NJ_002: re-aggregate daily data by month
nj_002_monthly as (
    select
        date_trunc('month', cast(date as date)) as month,
        movie_id,
        'NJ_002' as location,
        sum(ticket_amount) as tickets_sold,
        sum(total_earned)  as revenue
    from {{ ref('stg_nj002') }}
    group by 1, 2
),

-- NJ_003: keep tickets only; movie_id comes from `details`
nj_003_monthly as (
    select
        date_trunc('month', cast(timestamp as date)) as month,
        details as movie_id,
        'NJ_003' as location,
        sum(amount)      as tickets_sold,
        sum(total_value) as revenue
    from {{ ref('stg_nj003') }}
    where product_type = 'ticket'
      and details is not null
    group by 1, 2
)

select month, movie_id, location, tickets_sold, revenue from nj_001_monthly
union all
select month, movie_id, location, tickets_sold, revenue from nj_002_monthly
union all
select month, movie_id, location, tickets_sold, revenue from nj_003_monthly
