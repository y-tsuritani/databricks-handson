-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 01 スキーマと Volume を作る
-- MAGIC
-- MAGIC **全体の中での位置**：手順 2 / 4（README の「全体の流れ」を参照）
-- MAGIC
-- MAGIC | 手順 | 内容 | 場所 |
-- MAGIC |---|---|---|
-- MAGIC | 1 | カタログ `ontobricks_lab` を作る | 画面（README） |
-- MAGIC | **2** | **スキーマと Volume を作る** | **このノートブック** |
-- MAGIC | 3 | `samples.bakehouse` をコピーする | 02_copy_bakehouse |
-- MAGIC | 4 | テーブルとカラムにコメントをつける | 03_add_comments |
-- MAGIC
-- MAGIC **前提**：手順 1 でカタログ `ontobricks_lab` を画面から作ってあること。
-- MAGIC
-- MAGIC カタログを SQL（`CREATE CATALOG`）で作らないのは、Default Storage が有効でメタストアに保存先（storage root）がない
-- MAGIC アカウントでは、`UC_METASTORE_STORAGE_ROOT_URL_NOT_FOUND_WITH_DEFAULT_STORAGE` で失敗するため。
-- MAGIC カタログがすでにあっても、`IF NOT EXISTS` をつけても同じエラーになる。

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 2-1 スキーマを作る
-- MAGIC
-- MAGIC **目的**：オントロジーの元になるデータと、OntoBricks が使う保存場所を分けておく。分けておくと、OntoBricks に読ませる範囲を `bakehouse` スキーマだけに絞れる。
-- MAGIC
-- MAGIC **やること**：スキーマを 2 つ作る。
-- MAGIC
-- MAGIC | スキーマ | 入れるもの |
-- MAGIC |---|---|
-- MAGIC | `ontobricks_lab.bakehouse` | `samples.bakehouse` からコピーした 6 テーブル（手順 3） |
-- MAGIC | `ontobricks_lab.app` | OntoBricks が使う Volume（2-2） |

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.bakehouse
  COMMENT 'Copy of samples.bakehouse (a fictional bakery franchise business)';

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.app
  COMMENT 'Storage used by the OntoBricks app';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 2-2 Volume を作る
-- MAGIC
-- MAGIC **目的**：OntoBricks は、作ったオントロジーやマッピングなどの定義（レジストリ）を UC Volume に保存する。その置き場所を用意する。
-- MAGIC
-- MAGIC **やること**：`ontobricks_lab.app` スキーマに Volume `registry` を作る。OntoBricks のデプロイ設定で、この Volume を指定する。

-- COMMAND ----------

CREATE VOLUME IF NOT EXISTS ontobricks_lab.app.registry
  COMMENT 'OntoBricks registry';
