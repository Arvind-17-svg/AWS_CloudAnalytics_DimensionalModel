
{{ config(
    materialized='table',
    file_format='delta',
    tags=['dimension', 'scd1']
) }}
 
SELECT
    region_key,
    region_code,
    region_name
FROM {{ source('aws_dw', 'dim_region') }}