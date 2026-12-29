WITH player_games AS (
    SELECT
        lgp.white_player_hk AS player_hk,
        sg.white_rating AS player_rating,
        CASE
            WHEN sg.winner = 'white' THEN 'win'
            WHEN sg.winner = 'draw' THEN 'draw'
            ELSE 'loss'
        END AS result
    FROM {{ ref('link_game_participants') }} AS lgp
    INNER JOIN {{ ref('sat_game_details') }} AS sg
        ON lgp.game_hk = sg.game_hk

    UNION ALL

    SELECT
        lgp.black_player_hk AS player_hk,
        sg.black_rating AS player_rating,
        CASE
            WHEN sg.winner = 'black' THEN 'win'
            WHEN sg.winner = 'draw' THEN 'draw'
            ELSE 'loss'
        END AS result
    FROM {{ ref('link_game_participants') }} AS lgp
    INNER JOIN {{ ref('sat_game_details') }} AS sg
        ON lgp.game_hk = sg.game_hk
)

SELECT
    hp.player_id,
    COUNT(*) AS total_games,
    SUM(CASE WHEN pg.result = 'win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN pg.result = 'loss' THEN 1 ELSE 0 END) AS losses,
    SUM(CASE WHEN pg.result = 'draw' THEN 1 ELSE 0 END) AS draws,
    ROUND(100.0 * AVG(CASE WHEN pg.result = 'win' THEN 1.0 ELSE 0.0 END), 2) AS win_rate_pct,
    ROUND(AVG(pg.player_rating), 0) AS avg_rating
FROM player_games AS pg
INNER JOIN {{ ref('hub_player') }} AS hp
    ON pg.player_hk = hp.player_hk
GROUP BY hp.player_id
