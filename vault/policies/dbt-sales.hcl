# Доступ dbt-sales к секретам DWH и своим схемам
path "secret/data/dwh/dbt-sales" {
  capabilities = ["read"]
}

path "secret/data/dwh/shared" {
  capabilities = ["read"]
}

path "database/creds/dbt-sales" {
  capabilities = ["read"]
}