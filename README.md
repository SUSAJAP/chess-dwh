# Chess DWH — Учебный Data Engineering проект (Lichess Analytics)

End-to-end учебный проект хранилища данных (DWH) на датасете из **20 058 шахматных партий Lichess** (`games.csv`).

## Архитектура потока данных

```text
games.csv ──(Python)──▶ PostgreSQL [raw] ──(dbt / SQL)──▶ [stg] ──▶ [dds: Data Vault 2.0] ──▶ [mart: витрины]
```

### Слои хранилища
- **`raw`** — сырые данные из CSV «как есть» (`TEXT`) + технические поля `record_source` и `loaded_at`.
- **`stg`** (`VIEW`) — очистка 945 дубликатов (`ROW_NUMBER()`), приведение типов и дат из Unix-миллисекунд (`1.50421E+12`), генерация MD5 хэш-ключей.
- **`dds`** (`TABLE`, **Data Vault 2.0**):
  - **Hubs:** `hub_game`, `hub_player`, `hub_opening`
  - **Link:** `link_game_participants`
  - **Satellite:** `sat_game_details`
- **`mart`** (`TABLE`, аналитические витрины):
  - `mart_opening_stats` — популярность дебютов, % побед белых/чёрных, среднее число ходов и рейтинг.
  - `mart_player_stats` — статистика игроков (партии, победы/поражения/ничьи, винрейт, средний рейтинг).

## Стек
- **Linux** + **Docker / Docker Compose**
- **PostgreSQL 16**
- **Python 3** (`pandas`, `SQLAlchemy`, `psycopg`, `python-dotenv`)
- **dbt-core / dbt-postgres** (8 моделей + 33 автотеста качества данных)

## Быстрый запуск локально

1. Скопируйте шаблон переменных окружения:
   ```bash
   cp .env.example .env
   ```
2. Положите файл датасета `games.csv` в `data/raw/games.csv`.
3. Поднимите PostgreSQL в Docker:
   ```bash
   docker compose up -d
   ```
4. Создайте виртуальное окружение и установите зависимости:
   ```bash
   python3 -m venv .venv
   # Bash / Zsh:
   source .venv/bin/activate
   # Fish:
   # source .venv/bin/activate.fish
   pip install -r requirements.txt
   ```
5. Загрузите сырые данные в `raw.games`:
   ```bash
   python scripts/load_raw_games.py
   ```
6. Соберите слои `stg` → `dds` → `mart` и прогоните тесты качества данных:
   ```bash
   # Bash / Zsh:
   set -a && source .env && set +a
   # Fish:
   # for line in (cat .env); export $line; end

   dbt build --project-dir dbt --profiles-dir dbt
   ```
7. Выполните аналитические запросы к витринам:
   ```bash
   docker exec -i chess_postgres psql -U chess_user -d chess_dwh < sql/analytics_queries.sql
   ```
