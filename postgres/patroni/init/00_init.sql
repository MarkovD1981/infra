-- ============================================================
-- Инициализация DWH: роли, схемы, права под все будущие домены
-- ============================================================

-- Роли (пароли — из env при первом запуске; в проде — Vault)
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_shared') THEN
    CREATE ROLE dbt_shared LOGIN PASSWORD 'shared_pass';
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_sales') THEN
    CREATE ROLE dbt_sales LOGIN PASSWORD 'sales_pass';
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_customers') THEN
    CREATE ROLE dbt_customers LOGIN PASSWORD 'customers_pass';
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_inventory') THEN
    CREATE ROLE dbt_inventory LOGIN PASSWORD 'inventory_pass';
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_logistics') THEN
    CREATE ROLE dbt_logistics LOGIN PASSWORD 'logistics_pass';
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'bi_reader') THEN
    CREATE ROLE bi_reader LOGIN PASSWORD 'bi_pass';
  END IF;
END
$$;

-- Схемы под каждый домен (stg/core/mart)
CREATE SCHEMA IF NOT EXISTS stg_shared;
CREATE SCHEMA IF NOT EXISTS core_shared;

CREATE SCHEMA IF NOT EXISTS stg_sales;
CREATE SCHEMA IF NOT EXISTS core_sales;
CREATE SCHEMA IF NOT EXISTS mart_sales;

CREATE SCHEMA IF NOT EXISTS stg_customers;
CREATE SCHEMA IF NOT EXISTS core_customers;
CREATE SCHEMA IF NOT EXISTS mart_customers;

CREATE SCHEMA IF NOT EXISTS stg_inventory;
CREATE SCHEMA IF NOT EXISTS core_inventory;
CREATE SCHEMA IF NOT EXISTS mart_inventory;

CREATE SCHEMA IF NOT EXISTS stg_logistics;
CREATE SCHEMA IF NOT EXISTS core_logistics;
CREATE SCHEMA IF NOT EXISTS mart_logistics;

CREATE SCHEMA IF NOT EXISTS raw;  -- сырые данные (ELT)

-- Права: каждая роль владеет своими схемами
GRANT USAGE, CREATE ON SCHEMA stg_shared, core_shared TO dbt_shared;
GRANT USAGE, CREATE ON SCHEMA stg_sales, core_sales, mart_sales TO dbt_sales;
GRANT USAGE, CREATE ON SCHEMA stg_customers, core_customers, mart_customers TO dbt_customers;
GRANT USAGE, CREATE ON SCHEMA stg_inventory, core_inventory, mart_inventory TO dbt_inventory;
GRANT USAGE, CREATE ON SCHEMA stg_logistics, core_logistics, mart_logistics TO dbt_logistics;

-- Доменные роли читают shared
GRANT USAGE ON SCHEMA core_shared TO dbt_sales, dbt_customers, dbt_inventory, dbt_logistics;
GRANT SELECT ON ALL TABLES IN SCHEMA core_shared TO dbt_sales, dbt_customers, dbt_inventory, dbt_logistics;

-- dbt_shared читает raw
GRANT USAGE ON SCHEMA raw TO dbt_shared, dbt_sales, dbt_customers, dbt_inventory, dbt_logistics;

-- BI читает только mart_*
GRANT USAGE ON SCHEMA mart_sales, mart_customers, mart_inventory, mart_logistics TO bi_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA mart_sales, mart_customers, mart_inventory, mart_logistics TO bi_reader;

-- Будущие таблицы: права на автоматически создаваемые объекты
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_shared IN SCHEMA core_shared
  GRANT SELECT ON TABLES TO dbt_sales, dbt_customers, dbt_inventory, dbt_logistics;
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_sales IN SCHEMA mart_sales GRANT SELECT ON TABLES TO bi_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_customers IN SCHEMA mart_customers GRANT SELECT ON TABLES TO bi_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_inventory IN SCHEMA mart_inventory GRANT SELECT ON TABLES TO bi_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_logistics IN SCHEMA mart_logistics GRANT SELECT ON TABLES TO bi_reader;

-- Схема public — закрыть от всех, кроме владельца
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT ALL ON SCHEMA public TO postgres;