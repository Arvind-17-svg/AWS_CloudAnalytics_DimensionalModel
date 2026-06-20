{{ config(
    materialized='table',
    file_format='delta',
    tags=['dimension']
) }}
 
SELECT
    date_key,
    date,
    day_of_month,
    week_of_year,
    month,
    quarter,
    year,
    is_month_end
FROM {{ source('aws_dw', 'dim_time') }}