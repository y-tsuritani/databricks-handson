-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 01 カタログ・スキーマ・Volume を作る
-- MAGIC
-- MAGIC ワークスペースにデフォルトストレージがない場合は、`CREATE CATALOG` に
-- MAGIC `MANAGED LOCATION 's3://...'` を指定する必要がある。
-- MAGIC
-- MAGIC 作成後、カタログをこのワークスペースだけに紐づける（README の「カタログをワークスペースに紐づける」）。

-- COMMAND ----------

CREATE CATALOG IF NOT EXISTS ontobricks_lab
  COMMENT 'OntoBricks hands-on: build an ontology from samples.bakehouse';

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.bakehouse
  COMMENT 'Copy of samples.bakehouse (a fictional bakery franchise business)';

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.app
  COMMENT 'Storage used by the OntoBricks app';

-- COMMAND ----------

CREATE VOLUME IF NOT EXISTS ontobricks_lab.app.registry
  COMMENT 'OntoBricks registry';
