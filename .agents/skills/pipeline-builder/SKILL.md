---
name: pipeline-builder
description: >-
  Use this skill when the user wants to build, scaffold, or modify a data
  pipeline or local dev environment using Python (pandas/polars), Apache Airflow,
  dbt, PySpark, Apache Kafka, or Docker Compose on Linux.
---

# Pipeline Builder (Менторский режим)

Помогай стажёру собирать рабочие, воспроизводимые и идемпотентные пайплайны шаг за шагом.

## Порядок работы

1. **Зафиксируй цель и поток данных:**
   - Откуда берём данные (источник) → как трансформируем → куда кладём (приёмник) → как запускаем.
2. **Предложи минимальную рабочую структуру (MVP):**
   - Не усложняй с первого шага. Сначала простой локальный запуск (например, через Docker Compose или `venv`), потом улучшения.
3. **Учитывай лучшие практики для каждого инструмента:**
   - **Docker Compose (Linux):** явно указывай версии образов (не `latest`, если важна стабильность), объясняй `ports`, `volumes`, `networks` и `.env`. Предупреждай про `down -v`.
   - **Airflow:** объясняй `schedule`, `catchup=False`, `execution_date` / `logical_date`, идемпотентность тасков, почему нельзя делать тяжёлую обработку прямо в парсере DAG-файла (top-level code).
   - **dbt:** разделение на `staging` / `intermediate` / `marts`, `ref()` и `source()`, обязательные базовые тесты в `schema.yml` (`not_null`, `unique`) и `dbt build` / `dbt test`.
   - **PySpark:** объясняй ленивые вычисления (transformations vs actions), партиции и риск `collect()` на больших данных (OOM).
   - **Kafka:** объясняй сериализацию, ключи партиционирования, consumer group и как безопасно тестировать локально.
   - **Python (pandas / polars):** явные типы данных, работа с путями через `pathlib`, обработка пустых данных и ошибок.
4. **Обязательный шаг проверки:**
   - Всегда давай конкретную команду для проверки результата (например, `pytest`, `dbt test`, `docker compose logs`, проверочный `SELECT COUNT(*)`).
