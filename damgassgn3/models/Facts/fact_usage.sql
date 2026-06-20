{{ config(
    materialized='incremental',
    file_format='delta',
    incremental_strategy='merge',
    unique_key=['date_key', 'account_key', 'service_key', 'region_key', 'usage_type'],
    partition_by=['year', 'month'],
    tags=['fact']
) }}
 
 SELECT
    fu.date_key,
    fu.account_key,
    fu.service_key,
    fu.region_key,
    fu.usage_type,
    fu.usage_qty,
    fu.usage_unit,
    fu.blended_cost,
    fu.unblended_cost,
    fu.effective_cost,
    fu.year,
    fu.month
FROM {{ source('aws_dw', 'fact_usage') }} fu
 
-- Validate FKs exist in dims (inner joins act as FK guard)
INNER JOIN {{ ref('dim_time') }}    t ON fu.date_key    = t.date_key
INNER JOIN {{ ref('dim_account') }} a ON fu.account_key = a.account_key
INNER JOIN {{ ref('dim_service') }} s ON fu.service_key = s.service_key
INNER JOIN {{ ref('dim_region') }}  r ON fu.region_key  = r.region_key
 
{% if is_incremental() %}
  -- On incremental runs, only process new/changed partitions
  WHERE fu.year  >= (SELECT MAX(year)  FROM {{ this }})
    AND fu.month >= (SELECT MAX(month) FROM {{ this }} WHERE year = fu.year)
{% endif %}
 