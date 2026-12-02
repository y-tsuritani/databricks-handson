-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 01 カタログ・スキーマ・Volume を作る
-- MAGIC
-- MAGIC アカウントで Default Storage が有効で、メタストアに保存先（storage root）がない場合、
-- MAGIC 下の `CREATE CATALOG` は `UC_METASTORE_STORAGE_ROOT_URL_NOT_FOUND_WITH_DEFAULT_STORAGE` で失敗する。
-- MAGIC そのときは、カタログだけ Catalog Explorer の「Create catalog」から Default Storage を選んで作り、
-- MAGIC このノートブックを上から実行し直す（`IF NOT EXISTS` なので、カタログの作成は飛ばされる）。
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
