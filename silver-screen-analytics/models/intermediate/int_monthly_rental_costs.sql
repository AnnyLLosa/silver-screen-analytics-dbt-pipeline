-- Monthly rental cost per movie and location. Grain: rental_month x movie_id x location.
with invoice_cleaning as (

    select
        invoice_id,
        movie_id,
        date_trunc('month', month) as rental_month,

        case
            when location is null or upper(location) = 'UNKNOWN'
            then 'UNKNOWN LOCATION'
            else upper(location)
        end as location,

        -- Negative amounts are treated as sign errors in the invoice (see README, design decisions)
        abs(coalesce(rental_cost, 0)) as rental_cost

    from {{ ref('stg_invoices') }}
    where month is not null

),

aggregated as (

    select
        rental_month,
        movie_id,
        location,
        sum(rental_cost)    as total_rental_cost,
        count(invoice_id)   as invoice_count,
        avg(rental_cost)    as average_rental_cost
    from invoice_cleaning
    where rental_cost > 0
    group by rental_month, movie_id, location

)

select
    rental_month,
    movie_id,
    location,
    total_rental_cost,
    invoice_count,
    average_rental_cost,

    case
        when total_rental_cost > 200000  then 'High Cost Rental'
        when total_rental_cost >= 50000  then 'Medium Cost Rental'
        else 'Low Cost Rental'
    end as cost_category,

    extract(year  from rental_month) as rental_year,
    extract(month from rental_month) as rental_month_num,
    current_timestamp as processed_at

from aggregated
