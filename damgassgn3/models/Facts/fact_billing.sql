{{ config(
    materialized='incremental',
    file_format='delta',
    incremental_strategy='merge',
    unique_key=['invoice_date_key', 'account_key', 'service_key', 'invoice_no'],
    partition_by=['year', 'month'],
    tags=['fact']
) }}

SELECT
    fb.invoice_date_key,
    fb.account_key,
    fb.service_key,
    fb.invoice_no,
    fb.line_amount,
    fb.year,
    fb.month
FROM {{ source('aws_dw', 'fact_billing') }} fb
 
-- FK guards via inner joins
INNER JOIN {{ ref('dim_time') }}    t ON fb.invoice_date_key = t.date_key
INNER JOIN {{ ref('dim_account') }} a ON fb.account_key      = a.account_key
INNER JOIN {{ ref('dim_service') }} s ON fb.service_key      = s.service_key
 
{% if is_incremental() %}
  WHERE fb.year  >= (SELECT MAX(year)  FROM {{ this }})
    AND fb.month >= (SELECT MAX(month) FROM {{ this }} WHERE year = fb.year)
{% endif %}