-- Инициализация слоёв нашего учебного DWH (Data Warehouse)
-- Выполняется автоматически при первом создании базы данных PostgreSQL

CREATE SCHEMA IF NOT EXISTS raw;   -- Сырые данные «как есть» из CSV
CREATE SCHEMA IF NOT EXISTS stg;   -- Staging: очищенные данные и правильные типы
CREATE SCHEMA IF NOT EXISTS dds;   -- Detailed Data Store: Data Vault 2.0 (Hubs, Links, Satellites)
CREATE SCHEMA IF NOT EXISTS mart;  -- Data Marts: готовые витрины для аналитики
