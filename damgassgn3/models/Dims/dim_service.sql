
{{ config(
    materialized='table',
    file_format='delta',
    tags=['dimension', 'scd1']
) }}

SELECT
    service_key,
    aws_service_name,
    product_family,
    pricing_model
FROM {{ source('aws_dw', 'dim_service') }}