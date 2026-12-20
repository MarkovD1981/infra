~/work/infra/
├── .git/
├── .github/
│   └── workflows/
│       └── ci.yml
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── helm/
│   ├── airflow/
│   │   └── values.yaml
│   └── dbt-runner/
│       └── values.yaml
├── k8s/
│   └── namespaces.yaml
├── postgres/
│   ├── patroni/
│   │   ├── patroni-0.yml
│   │   ├── patroni-1.yml
│   │   ├── patroni-2.yml
│   │   └── init/
│   │       └── 00_init.sql
│   └── haproxy/
│       └── haproxy.cfg
├── vault/
│   └── policies/
│       ├── dbt-sales.hcl
│       ├── dbt-shared.hcl
│       └── airflow.hcl
├── docker-compose.dev.yaml
├── Makefile
├── .env.example
├── .gitignore
├── readme.md
└── runbook.md

# infra

Инфраструктура DWH, Airflow, секретов и CI для доменных dbt-репозиториев.

## Что внутри

- `terraform/` — K8s namespace, базовые ресурсы
- `helm/` — Airflow и dbt-runner
- `postgres/patroni/` — конфиги Patroni (эталон для прода)
- `postgres/haproxy/` — HAProxy (primary/replica)
- `vault/` — политики доступа
- `docker-compose.dev.yaml` — локальное окружение (Postgres + Airflow + Vault)

## Быстрый старт (dev)

```bash
cp .env.example .env
make up
# Airflow: http://localhost:8080 (admin/admin)
# Vault:   http://localhost:8200 (token: root)
