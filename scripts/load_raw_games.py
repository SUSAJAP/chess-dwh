"""Загрузка сырого файла games.csv в слой raw (PostgreSQL).

Принципы Data Engineering, реализованные в скрипте:
1. Безопасность: креды читаются из .env, а не хранятся в коде.
2. Слой raw «как есть»: все колонки CSV грузятся как TEXT, чтобы падение
   на «грязных» данных не останавливало загрузку. Типы приведём в слое stg.
3. Метаданные загрузки: добавляем loaded_at и record_source (нужны для Data Vault).
4. Идемпотентность: очистка и вставка идут в одной транзакции — повторный запуск
   даст ровно те же строки без дублей.
"""

from datetime import datetime, timezone
import os
from pathlib import Path

from dotenv import load_dotenv
import pandas as pd
from sqlalchemy import create_engine, text


PROJECT_ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = PROJECT_ROOT / "data" / "raw" / "games.csv"
RECORD_SOURCE = "lichess_games_csv"

CREATE_RAW_TABLE_SQL = """
CREATE TABLE IF NOT EXISTS raw.games (
    id              TEXT,
    rated           TEXT,
    created_at      TEXT,
    last_move_at    TEXT,
    turns           TEXT,
    victory_status  TEXT,
    winner          TEXT,
    increment_code  TEXT,
    white_id        TEXT,
    white_rating    TEXT,
    black_id        TEXT,
    black_rating    TEXT,
    moves           TEXT,
    opening_eco     TEXT,
    opening_name    TEXT,
    opening_ply     TEXT,
    record_source   TEXT NOT NULL,
    loaded_at       TIMESTAMPTZ NOT NULL
);
"""


def get_database_url() -> str:
    """Собирает строку подключения к PostgreSQL из переменных окружения (.env)."""
    load_dotenv(PROJECT_ROOT / ".env")

    user = os.environ["POSTGRES_USER"]
    password = os.environ["POSTGRES_PASSWORD"]
    host = os.environ.get("POSTGRES_HOST", "localhost")
    port = os.environ.get("POSTGRES_PORT", "5432")
    db = os.environ["POSTGRES_DB"]

    return f"postgresql+psycopg://{user}:{password}@{host}:{port}/{db}"


def extract_csv(csv_path: Path) -> pd.DataFrame:
    """Читает CSV как текст и добавляет технические колонки загрузки."""
    if not csv_path.exists():
        raise FileNotFoundError(f"Файл не найден: {csv_path}")

    df = pd.read_csv(csv_path, dtype=str, keep_default_na=False)
    df["record_source"] = RECORD_SOURCE
    df["loaded_at"] = datetime.now(timezone.utc)
    return df


def load_to_raw(df: pd.DataFrame, database_url: str) -> int:
    """Идемпотентно загружает DataFrame в таблицу raw.games внутри одной транзакции."""
    engine = create_engine(database_url)

    with engine.begin() as conn:
        conn.execute(text(CREATE_RAW_TABLE_SQL))
        conn.execute(text("TRUNCATE TABLE raw.games;"))
        df.to_sql(
            name="games",
            schema="raw",
            con=conn,
            if_exists="append",
            index=False,
            method="multi",
            chunksize=1000,
        )
        row_count = conn.execute(text("SELECT COUNT(*) FROM raw.games;")).scalar_one()

    return int(row_count)


def main() -> None:
    print(f"1. Читаем файл: {CSV_PATH}")
    df = extract_csv(CSV_PATH)
    print(f"   Прочитано строк из CSV: {len(df)}")

    print("2. Подключаемся к PostgreSQL и загружаем в raw.games...")
    database_url = get_database_url()
    loaded_rows = load_to_raw(df, database_url)

    print(f"3. Готово! В таблице raw.games сейчас {loaded_rows} строк.")


if __name__ == "__main__":
    main()
