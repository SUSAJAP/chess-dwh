WITH games_enriched AS (
    SELECT
        ho.opening_eco,
        ho.opening_name,
        sg.winner,
        sg.turns,
        (sg.white_rating + sg.black_rating) / 2.0 AS avg_game_rating
    FROM {{ ref('link_game_participants') }} AS lgp
    INNER JOIN {{ ref('hub_opening') }} AS ho
        ON lgp.opening_hk = ho.opening_hk
    INNER JOIN {{ ref('sat_game_details') }} AS sg
        ON lgp.game_hk = sg.game_hk
)

SELECT
    opening_eco,
    opening_name,
    COUNT(*) AS games_count,
    SUM(CASE WHEN winner = 'white' THEN 1 ELSE 0 END) AS white_wins,
    SUM(CASE WHEN winner = 'black' THEN 1 ELSE 0 END) AS black_wins,
    SUM(CASE WHEN winner = 'draw' THEN 1 ELSE 0 END) AS draws,
    ROUND(100.0 * AVG(CASE WHEN winner = 'white' THEN 1.0 ELSE 0.0 END), 2) AS white_win_rate_pct,
    ROUND(100.0 * AVG(CASE WHEN winner = 'black' THEN 1.0 ELSE 0.0 END), 2) AS black_win_rate_pct,
    ROUND(AVG(turns), 1) AS avg_turns,
    ROUND(AVG(avg_game_rating), 0) AS avg_rating
FROM games_enriched
GROUP BY opening_eco, opening_name
