-- Final table. Grain: one row per movie_id x month x location.
-- FULL OUTER JOIN so that a rental cost with zero ticket sales (a loss) is not dropped.
with

movie_info as (
    select movie_id, movie_title, genre, studio
    from {{ ref('int_movies_cleaned') }}
),

ticket_sales as (
    select month, movie_id, location, tickets_sold, revenue
    from {{ ref('int_unified_ticket_sales') }}
),

rental_costs as (
    select
        rental_month as month,
        movie_id,
        location,
        total_rental_cost as rental_cost
    from {{ ref('int_monthly_rental_costs') }}
),

combined as (
    select
        coalesce(ts.movie_id, rc.movie_id) as movie_id,
        coalesce(ts.month,    rc.month)    as month,
        coalesce(ts.location, rc.location) as location,
        coalesce(ts.tickets_sold, 0)       as tickets_sold,
        coalesce(ts.revenue, 0)            as revenue,
        coalesce(rc.rental_cost, 0)        as rental_cost
    from ticket_sales ts
    full outer join rental_costs rc
        on  ts.movie_id = rc.movie_id
        and ts.month    = rc.month
        and ts.location = rc.location
)

select
    c.movie_id,
    mi.movie_title,
    mi.genre,
    mi.studio,
    c.month,
    c.location,
    c.rental_cost,
    c.tickets_sold,
    c.revenue,
    c.revenue - c.rental_cost as net_profit,
    current_timestamp as processed_at
from combined c
left join movie_info mi
    on c.movie_id = mi.movie_id
