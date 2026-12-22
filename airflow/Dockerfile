FROM apache/airflow:2.9.3

USER airflow

# dbt-core + dbt-postgres
RUN pip install --no-cache-dir \
    dbt-core==1.8.4 \
    dbt-postgres==1.8.2

USER airflow
