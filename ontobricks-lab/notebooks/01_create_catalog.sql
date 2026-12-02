-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 01 スキーマ・Volume を作る
-- MAGIC
-- MAGIC 先にカタログ `ontobricks_lab` を Catalog Explorer の画面から作っておく（README の「カタログを作る」）。
-- MAGIC
-- MAGIC カタログを SQL（`CREATE CATALOG`）で作らないのは、Default Storage が有効でメタストアに保存先（storage root）が
-- MAGIC ないアカウントでは、`UC_METASTORE_STORAGE_ROOT_URL_NOT_FOUND_WITH_DEFAULT_STORAGE` で失敗するため。
-- MAGIC カタログがすでにあっても、`IF NOT EXISTS` をつけても同じエラーになる。

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.bakehouse
  COMMENT 'Copy of samples.bakehouse (a fictional bakery franchise business)';

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.app
  COMMENT 'Storage used by the OntoBricks app';

-- COMMAND ----------

CREATE VOLUME IF NOT EXISTS ontobricks_lab.app.registry
  COMMENT 'OntoBricks registry';
