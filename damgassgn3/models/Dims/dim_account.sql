{{ config(
    materialized='table',
    file_format='delta',
    tags=['dimension', 'scd2']
) }}
 
SELECT
    account_key,
    account_id,
    payer_id,
    org_unit,
    customer_name,
    cost_center,
    effective_from,
    effective_to,
    is_current
FROM {{ source('aws_dw', 'dim_account') }}