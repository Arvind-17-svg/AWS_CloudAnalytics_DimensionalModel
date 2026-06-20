{{ config(
    materialized='table',
    file_format='delta',
    tags=['dimension']
) }}


SELECT
    tag_key,
    tag_name,
    tag_value
FROM {{ source('aws_dw', 'dim_tag') }}