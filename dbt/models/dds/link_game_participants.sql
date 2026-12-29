SELECT DISTINCT
    game_link_hk,
    game_hk,
    white_player_hk,
    black_player_hk,
    opening_hk,
    load_dts,
    record_source
FROM {{ ref('stg_games') }}
