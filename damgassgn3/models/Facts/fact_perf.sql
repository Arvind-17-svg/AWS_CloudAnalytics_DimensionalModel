{{ config(
    materialized='incremental',
    file_format='delta',
    incremental_strategy='merge',
    unique_key=['hour_key', 'account_key', 'instance_key', 'metric_name'],
    partition_by=['year', 'month'],
    tags=['fact']
) }}

SELECT
    fp.hour_key,
    fp.account_key,
    fp.region_key,
    fp.instance_key,
    fp.metric_name,
    fp.p50,
    fp.p95,
    fp.p99,
    fp.avg_v,
    fp.year,
    fp.month
FROM {{ source('aws_dw', 'fact_perf') }} fp
 
-- FK guards via inner joins
INNER JOIN {{ ref('dim_time') }}     t  ON fp.hour_key     = t.date_key
INNER JOIN {{ ref('dim_account') }}  a  ON fp.account_key  = a.account_key
INNER JOIN {{ ref('dim_region') }}   r  ON fp.region_key   = r.region_key
INNER JOIN {{ ref('dim_instance') }} di ON fp.instance_key = di.instance_key
 
{% if is_incremental() %}
  WHERE fp.year  >= (SELECT MAX(year)  FROM {{ this }})
    AND fp.month >= (SELECT MAX(month) FROM {{ this }} WHERE year = fp.year)
{% endif %}