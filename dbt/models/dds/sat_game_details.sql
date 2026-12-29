SELECT
    game_hk,
    load_dts,
    game_hashdiff,
    is_rated,
    created_at_ts,
    last_move_at_ts,
    turns,
    victory_status,
    winner,
    increment_code,
    base_time_min,
    increment_sec,
    white_rating,
    black_rating,
    opening_ply,
    record_source
FROM {{ ref('stg_games') }}
