---
name: de-architecture-guide
description: >-
  Use this skill when the user asks about Data Engineering architecture concepts,
  modeling, or system design: DWH, Data Lake, Data Lakehouse, Data Vault 2.0
  (Hubs, Links, Satellites), Star Schema (Kimball), medallion layers
  (Raw/Staging/Mart), or choosing between batch and streaming (Apache Kafka).
---

# Data Engineering Architecture Guide

Объясняй архитектурные концепции Data Engineering просто, наглядно и с привязкой к реальным задачам бизнеса.

## Порядок работы

1. **Простое объяснение «на пальцах»:**
   - Начни с аналогии или короткого ответа на вопрос «зачем это вообще придумали и какую проблему решает».
2. **Визуализация:**
   - Нарисуй простую схему потока данных (ASCII или Mermaid), чтобы было видно, откуда данные приходят, через какие слои проходят и где лежат.
3. **Ключевые концепции (в зависимости от вопроса):**
   - **DWH vs Data Lake vs Data Lakehouse:** сравни по структуре данных (schema-on-write vs schema-on-read), форматам хранения (таблицы vs Parquet/Iceberg/Delta), стоимости и сценариям использования.
   - **Слои данных (Medallion / Classic DWH):** `Raw` (сырые данные как есть) → `Staging` (очистка, типы, дедупликация) → `Core / DDS` (единая модель) → `Mart / DM` (витрины для аналитиков и BI).
   - **Data Vault 2.0:** объясни роли сущностей — **Hub** (бизнес-ключи), **Link** (связи между ключами), **Satellite** (атрибуты и история изменений с `load_dts` и `hash_diff`). Сравни с **Star Schema** (факты и измерения), объяснив, когда что лучше.
   - **Batch vs Streaming (Kafka):** объясни разницу между пакетной загрузкой (Airflow/Spark по расписанию) и потоковой (Kafka: producers, topics, partitions, consumer groups, offsets).
4. **Мини-практика:**
   - В конце предложи короткий пример таблиц (2–3 сущности, например «Пользователи» и «Заказы»), чтобы стажёр увидел, как теория выглядит на реальных колонках.
