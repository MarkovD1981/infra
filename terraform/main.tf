terraform {
  required_version = ">= 1.7"
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.14"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "dwh_host" {
  type    = string
  default = "postgres-primary.dwh.svc.cluster.local"
}

resource "kubernetes_namespace" "dwh" {
  metadata {
    name = "dwh"
  }
}

# Airflow ставится через Helm (values в helm/airflow/values.yaml)
# DWH (Patroni) — либо через оператор, либо через отдельный Helm-чарт
# Здесь — только namespace + базовые секреты