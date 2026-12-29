"""Синхронизация готовых витрин (mart) из PostgreSQL в ClickHouse (OLAP).

Зачем это нужно в реальном Data Engineering:
- PostgreSQL отлично хранит слои DWH (raw -> stg -> dds Data Vault -> mart).
- ClickHouse — колоночная OLAP-база на движке MergeTree, которая мгновенно
  считает аналитические агрегации и дашборды (Superset, Grafana, DataLens).
"""

import json
import os
from pathlib import Path

from dotenv import load_dotenv
import pandas as pd
import requests
from sqlalchemy import create_engine


PROJECT_ROOT = Path(__file__).resolve().parent.parent

DDL_STATEMENTS = [
    """
    CREATE TABLE IF NOT EXISTS chess_olap.mart_opening_stats (
        opening_eco         LowCardinality(String),
        opening_name        String,
        games_count         UInt32,
        white_wins          UInt32,
        black_wins          UInt32,
        draws               UInt32,
        white_win_rate_pct  Float64,
        black_win_rate_pct  Float64,
        avg_turns           Float64,
        avg_rating          Float64
    )
    ENGINE = MergeTree()
    ORDER BY (opening_eco, opening_name)
    """,
    """
    CREATE TABLE IF NOT EXISTS chess_olap.mart_player_stats (
        player_id     String,
        total_games   UInt32,
        wins          UInt32,
        losses        UInt32,
        draws         UInt32,
        win_rate_pct  Float64,
        avg_rating    Float64
    )
    ENGINE = MergeTree()
    ORDER BY (player_id)
    """,
]


def load_config() -> dict[str, str]:
    """Читает креды PostgreSQL и ClickHouse из .env."""
    load_dotenv(PROJECT_ROOT / ".env")
    return {
        "pg_url": (
            f"postgresql+psycopg://{os.environ['POSTGRES_USER']}:{os.environ['POSTGRES_PASSWORD']}"
            f"@{os.environ.get('POSTGRES_HOST', 'localhost')}:{os.environ.get('POSTGRES_PORT', '5432')}"
            f"/{os.environ['POSTGRES_DB']}"
        ),
        "ch_url": f"http://localhost:{os.environ.get('CLICKHOUSE_HTTP_PORT', '28123')}/",
        "ch_user": os.environ["CLICKHOUSE_USER"],
        "ch_password": os.environ["CLICKHOUSE_PASSWORD"],
        "ch_db": os.environ["CLICKHOUSE_DB"],
    }


def ch_execute(cfg: dict[str, str], query: str, data: str | None = None) -> str:
    """Отправляет SQL-запрос в ClickHouse через встроенный HTTP-интерфейс."""
    response = requests.post(
        cfg["ch_url"],
        params={"query": query, "database": cfg["ch_db"]},
        auth=(cfg["ch_user"], cfg["ch_password"]),
        data=data.encode("utf-8") if data is not None else None,
        timeout=30,
    )
    if not response.ok:
        raise RuntimeError(f"ClickHouse error ({response.status_code}): {response.text}")
    return response.text.strip()


def sync_table(pg_engine, cfg: dict[str, str], table_name: str) -> int:
    """Читает витрину из PostgreSQL (mart) и идемпотентно заливает в ClickHouse."""
    df = pd.read_sql(f"SELECT * FROM mart.{table_name}", pg_engine)

    # Конвертируем DataFrame в формат JSONEachRow (по одной JSON-строке на запись)
    records = df.to_dict(orient="records")
    payload = "\n".join(json.dumps(row, ensure_ascii=False) for row in records)

    # Идемпотентность: очищаем витрину в ClickHouse и заливаем свежий срез
    ch_execute(cfg, f"TRUNCATE TABLE {cfg['ch_db']}.{table_name}")
    ch_execute(
        cfg,
        f"INSERT INTO {cfg['ch_db']}.{table_name} FORMAT JSONEachRow",
        data=payload,
    )

    count = int(ch_execute(cfg, f"SELECT count() FROM {cfg['ch_db']}.{table_name}"))
    return count


def main() -> None:
    cfg = load_config()
    pg_engine = create_engine(cfg["pg_url"])

    print("1. Создаём таблицы MergeTree в ClickHouse (если ещё не созданы)...")
    for ddl in DDL_STATEMENTS:
        ch_execute(cfg, ddl)

    for table_name in ("mart_opening_stats", "mart_player_stats"):
        print(f"2. Синхронизируем mart.{table_name} -> {cfg['ch_db']}.{table_name}...")
        rows = sync_table(pg_engine, cfg, table_name)
        print(f"   Загружено строк в ClickHouse: {rows}")

    print("3. Готово! Витрины успешно перенесены в ClickHouse.")


if __name__ == "__main__":
    main()
