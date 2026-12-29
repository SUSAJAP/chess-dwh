WITH source AS (
    SELECT
        id,
        rated,
        created_at,
        last_move_at,
        turns,
        victory_status,
        winner,
        increment_code,
        white_id,
        white_rating,
        black_id,
        black_rating,
        moves,
        opening_eco,
        opening_name,
        opening_ply,
        record_source,
        loaded_at
    FROM {{ source('raw', 'games') }}
),

deduplicated AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY id
            ORDER BY loaded_at DESC, NULLIF(turns, '')::INTEGER DESC
        ) AS rn
    FROM source
    WHERE NULLIF(TRIM(id), '') IS NOT NULL
),

typed AS (
    SELECT
        TRIM(id) AS game_id,
        UPPER(TRIM(rated)) = 'TRUE' AS is_rated,
        TO_TIMESTAMP(NULLIF(created_at, '')::DOUBLE PRECISION / 1000.0) AS created_at_ts,
        TO_TIMESTAMP(NULLIF(last_move_at, '')::DOUBLE PRECISION / 1000.0) AS last_move_at_ts,
        NULLIF(turns, '')::INTEGER AS turns,
        LOWER(TRIM(victory_status)) AS victory_status,
        LOWER(TRIM(winner)) AS winner,
        TRIM(increment_code) AS increment_code,
        NULLIF(SPLIT_PART(TRIM(increment_code), '+', 1), '')::INTEGER AS base_time_min,
        NULLIF(SPLIT_PART(TRIM(increment_code), '+', 2), '')::INTEGER AS increment_sec,
        TRIM(white_id) AS white_player_id,
        NULLIF(white_rating, '')::INTEGER AS white_rating,
        TRIM(black_id) AS black_player_id,
        NULLIF(black_rating, '')::INTEGER AS black_rating,
        moves,
        UPPER(TRIM(opening_eco)) AS opening_eco,
        TRIM(opening_name) AS opening_name,
        NULLIF(opening_ply, '')::INTEGER AS opening_ply,
        record_source,
        loaded_at AS load_dts
    FROM deduplicated
    WHERE rn = 1
),

hashed AS (
    SELECT
        *,
        MD5(game_id) AS game_hk,
        MD5(LOWER(white_player_id)) AS white_player_hk,
        MD5(LOWER(black_player_id)) AS black_player_hk,
        MD5(opening_eco || '|' || LOWER(opening_name)) AS opening_hk,
        MD5(
            game_id || '|'
            || LOWER(white_player_id) || '|'
            || LOWER(black_player_id) || '|'
            || opening_eco || '|' || LOWER(opening_name)
        ) AS game_link_hk,
        MD5(
            COALESCE(is_rated::TEXT, '') || '|'
            || COALESCE(turns::TEXT, '') || '|'
            || COALESCE(victory_status, '') || '|'
            || COALESCE(winner, '') || '|'
            || COALESCE(increment_code, '') || '|'
            || COALESCE(white_rating::TEXT, '') || '|'
            || COALESCE(black_rating::TEXT, '') || '|'
            || COALESCE(opening_ply::TEXT, '')
        ) AS game_hashdiff
    FROM typed
)

SELECT
    game_hk,
    white_player_hk,
    black_player_hk,
    opening_hk,
    game_link_hk,
    game_hashdiff,
    game_id,
    is_rated,
    created_at_ts,
    last_move_at_ts,
    turns,
    victory_status,
    winner,
    increment_code,
    base_time_min,
    increment_sec,
    white_player_id,
    white_rating,
    black_player_id,
    black_rating,
    opening_eco,
    opening_name,
    opening_ply,
    record_source,
    load_dts
FROM hashed
