{{ config(
    materialized='table',
    file_format='delta',
    tags=['bridge']
) }}

SELECT
    resource_key,
    tag_key
FROM {{ source('aws_dw', 'bridge_resource_tag') }}