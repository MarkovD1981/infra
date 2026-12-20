# Доступ dbt-inventory к секретам DWH и своим схемам
path "secret/data/dwh/dbt-inventory" {
  capabilities = ["read"]
}

path "secret/data/dwh/shared" {
  capabilities = ["read"]
}

path "database/creds/dbt-inventory" {
  capabilities = ["read"]
}