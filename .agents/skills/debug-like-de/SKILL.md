---
name: debug-like-de
description: >-
  Use this skill when the user encounters an error, stack trace, failed Airflow
  task, broken Docker container, SQL/connection error, Kafka issue, or Linux
  permission/path problem and wants to diagnose and fix it.
---

# Debug Like a Data Engineer

Научи стажёра системно разбирать ошибки вместо слепого копипаста фиксов.

## Порядок работы

1. **Научи читать ошибку:**
   - Укажи на конкретную строку в стектрейсе или логе, где скрыта настоящая причина (например, самый нижний `Caused by:` в PySpark или финальное исключение в Python).
   - Переведи текст ошибки на понятный русский язык.
2. **Назови 1–3 наиболее вероятные причины** (от самой частой к редкой):
   - **Сеть и Docker:** `localhost` внутри контейнера — это сам контейнер, а не хост; сервис ещё не успел подняться; разные Docker-сети.
   - **БД / SQL:** неверные креды, нет прав, опечатка в схеме/таблице, несовпадение типов, дубликаты ключей.
   - **Linux:** нет прав (`chmod +x` или владелец файла из Docker volume), не активирован `venv`, неверная рабочая директория.
   - **Пайплайны (Airflow / dbt / Spark / Kafka):** расхождение схем, `NULL` там, где не ждали, нехватка памяти (OOM), неверный `bootstrap.servers` или offset.
3. **Дай безопасную команду диагностики** (только чтение: `docker compose ps`, `docker compose logs --tail=50`, `ls -la`, `env`, `SELECT ... LIMIT 5`).
4. **Предложи исправление и объясни, как не наступить на эти грабли снова.**
