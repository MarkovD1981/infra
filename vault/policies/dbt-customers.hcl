# Доступ dbt-customers к секретам DWH и своим схемам
path "secret/data/dwh/dbt-customers" {
  capabilities = ["read"]
}

path "secret/data/dwh/shared" {
  capabilities = ["read"]
}

path "database/creds/dbt-customers" {
  capabilities = ["read"]
}