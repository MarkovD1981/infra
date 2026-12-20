.PHONY: help up down logs ps clean init-db validate tf-plan tf-apply helm-lint

help:
	@echo "make up          — поднять локальное окружение (Postgres + Airflow)"
	@echo "make down        — остановить"
	@echo "make logs        — логи"
	@echo "make init-db     — применить 00_init.sql"
	@echo "make validate    — проверить patroni/haproxy конфиги"
	@echo "make tf-plan     — terraform plan"
	@echo "make tf-apply    — terraform apply"
	@echo "make helm-lint   — helm lint"

up:
	docker compose -f docker-compose.dev.yaml up -d
	@echo "Ждём Postgres..."
	@until docker compose -f docker-compose.dev.yaml exec -T postgres pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done
	@$(MAKE) init-db
	@echo "Готово. Airflow: http://localhost:8080"

down:
	docker compose -f docker-compose.dev.yaml down

logs:
	docker compose -f docker-compose.dev.yaml logs -f --tail=100

ps:
	docker compose -f docker-compose.dev.yaml ps

clean:
	docker compose -f docker-compose.dev.yaml down -v
	rm -rf .local/

init-db:
	docker compose -f docker-compose.dev.yaml exec -T postgres \
		psql -U postgres -d dwh -f /docker-entrypoint-initdb.d/00_init.sql

validate:
	@echo "Валидация Patroni-конфигов..."
	@for f in postgres/patroni/patroni-*.yml; do \
		python3 -c "import yaml,sys; yaml.safe_load(open('$$f'))" && echo "  OK $$f"; \
	done
	@echo "Валидация HAProxy..."
	@docker run --rm -v $(PWD)/postgres/haproxy:/usr/local/etc/haproxy:ro \
		haproxy:2.9 haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg

tf-plan:
	cd terraform && terraform init -backend=false && terraform plan

tf-apply:
	cd terraform && terraform init && terraform apply

helm-lint:
	helm lint helm/airflow
	helm lint helm/dbt-runner