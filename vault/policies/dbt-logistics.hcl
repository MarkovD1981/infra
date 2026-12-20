# Доступ dbt-logistics к секретам DWH и своим схемам
path "secret/data/dwh/dbt-logistics" {
  capabilities = ["read"]
}

path "secret/data/dwh/shared" {
  capabilities = ["read"]
}

path "database/creds/dbt-logistics" {
  capabilities = ["read"]
}