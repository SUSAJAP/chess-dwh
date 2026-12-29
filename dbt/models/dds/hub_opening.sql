SELECT
    opening_hk,
    MIN(opening_eco) AS opening_eco,
    MIN(opening_name) AS opening_name,
    MIN(load_dts) AS load_dts,
    MIN(record_source) AS record_source
FROM {{ ref('stg_games') }}
GROUP BY opening_hk
