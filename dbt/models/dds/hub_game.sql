SELECT DISTINCT
    game_hk,
    game_id,
    load_dts,
    record_source
FROM {{ ref('stg_games') }}
