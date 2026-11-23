{#
  Guards against losing money in the final join:
  total revenue and total rental cost in the mart must equal the totals
  coming from the intermediate models. Returns a row only when they differ.
#}
with mart as (
    select
        sum(revenue)     as revenue,
        sum(rental_cost) as rental_cost
    from {{ ref('fct_movie_performance_monthly') }}
),

source_totals as (
    select
        (select sum(revenue) from {{ ref('int_unified_ticket_sales') }})           as revenue,
        (select sum(total_rental_cost) from {{ ref('int_monthly_rental_costs') }}) as rental_cost
)

select
    mart.revenue              as mart_revenue,
    source_totals.revenue     as source_revenue,
    mart.rental_cost          as mart_rental_cost,
    source_totals.rental_cost as source_rental_cost
from mart
cross join source_totals
where mart.revenue     != source_totals.revenue
   or mart.rental_cost != source_totals.rental_cost
