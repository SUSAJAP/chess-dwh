-- ============================================================================
-- Аналитические запросы к витринам (слой mart)
-- Все запросы используют явный список колонок и LIMIT.
-- ============================================================================

-- 1. Топ-10 самых популярных дебютов
SELECT
    opening_eco,
    opening_name,
    games_count,
    white_win_rate_pct,
    black_win_rate_pct,
    avg_turns,
    avg_rating
FROM mart.mart_opening_stats
ORDER BY games_count DESC
LIMIT 10;

-- 2. Топ-5 дебютов по проценту побед белых (минимум 100 партий,
--    чтобы случайные дебюты с 1 партией и 100% побед не искажали рейтинг)
SELECT
    opening_eco,
    opening_name,
    games_count,
    white_win_rate_pct,
    black_win_rate_pct,
    avg_rating
FROM mart.mart_opening_stats
WHERE games_count >= 100
ORDER BY white_win_rate_pct DESC
LIMIT 5;

-- 3. Топ-10 самых активных игроков в датасете
SELECT
    player_id,
    total_games,
    wins,
    losses,
    draws,
    win_rate_pct,
    avg_rating
FROM mart.mart_player_stats
ORDER BY total_games DESC
LIMIT 10;
