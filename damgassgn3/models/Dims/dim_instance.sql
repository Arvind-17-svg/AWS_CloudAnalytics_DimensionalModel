{{ config(
    materialized='table',
    file_format='delta',
    tags=['dimension', 'scd2']
) }}
 
SELECT
    instance_key,
    instance_id,
    instance_type,
    tenancy,
    os,
    purchase_option,
    effective_from,
    effective_to,
    is_current
FROM {{ source('aws_dw', 'dim_instance') }}
