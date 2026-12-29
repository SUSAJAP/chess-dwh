WITH all_players AS (
    SELECT
        white_player_hk AS player_hk,
        white_player_id AS player_id,
        load_dts,
        record_source
    FROM {{ ref('stg_games') }}

    UNION ALL

    SELECT
        black_player_hk AS player_hk,
        black_player_id AS player_id,
        load_dts,
        record_source
    FROM {{ ref('stg_games') }}
)

SELECT
    player_hk,
    MIN(player_id) AS player_id,
    MIN(load_dts) AS load_dts,
    MIN(record_source) AS record_source
FROM all_players
GROUP BY player_hk
