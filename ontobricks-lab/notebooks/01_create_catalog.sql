-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 01 カタログの設定と、スキーマ・Volume の作成
-- MAGIC
-- MAGIC **全体の中での位置**：手順 2 / 4（README の「全体の流れ」を参照）
-- MAGIC
-- MAGIC | 手順 | 内容 | 場所 |
-- MAGIC |---|---|---|
-- MAGIC | 1 | カタログ `ontobricks_lab` を作る | 画面（README） |
-- MAGIC | **2** | **カタログの設定と、スキーマ・Volume の作成** | **このノートブック** |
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
-- MAGIC ## 2-1 カタログの Predictive Optimization を止める
-- MAGIC
-- MAGIC **目的**：手順 3 で作るテーブルに、自動の Liquid Clustering（`clusterByAuto`）が付かないようにする。
-- MAGIC
-- MAGIC メタストアで Predictive Optimization が有効だと、新しく作ったマネージドテーブルに自動でクラスタリングが付く。
-- MAGIC クラスタリングが付いたテーブルは、`DESCRIBE` の結果のカラムのあとに `# Clustering Information` と `# col_name` の 2 行が続く。
-- MAGIC OntoBricks（v0.9.4）は `DESCRIBE` の結果を全行カラムとして読むので、この 2 行が偽のカラムとして取り込まれてしまう。
-- MAGIC
-- MAGIC あとから `ALTER TABLE ... CLUSTER BY NONE` にしても 2 行は消えない。テーブルを作る前に止めておく必要がある。
-- MAGIC
-- MAGIC **やること**：このカタログだけ Predictive Optimization を止める。ほかのカタログには影響しない。

-- COMMAND ----------

ALTER CATALOG ontobricks_lab DISABLE PREDICTIVE OPTIMIZATION;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 2-2 スキーマを作る
-- MAGIC
-- MAGIC **目的**：オントロジーの元になるデータと、OntoBricks が使う保存場所を分けておく。分けておくと、OntoBricks に読ませる範囲を `bakehouse` スキーマだけに絞れる。
-- MAGIC
-- MAGIC **やること**：スキーマを 2 つ作る。
-- MAGIC
-- MAGIC | スキーマ | 入れるもの |
-- MAGIC |---|---|
-- MAGIC | `ontobricks_lab.bakehouse` | `samples.bakehouse` からコピーした 6 テーブル（手順 3） |
-- MAGIC | `ontobricks_lab.app` | OntoBricks が使う Volume（2-3）とナレッジグラフのテーブル |

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.bakehouse
  COMMENT 'Copy of samples.bakehouse (a fictional bakery franchise business)';

CREATE SCHEMA IF NOT EXISTS ontobricks_lab.app
  COMMENT 'Storage used by the OntoBricks app';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 2-3 Volume を作る
-- MAGIC
-- MAGIC **目的**：OntoBricks がファイル（アップロードした文書など）を置く場所を用意する。
-- MAGIC
-- MAGIC **やること**：`ontobricks_lab.app` スキーマに Volume `registry` を作る。

-- COMMAND ----------

CREATE VOLUME IF NOT EXISTS ontobricks_lab.app.registry
  COMMENT 'OntoBricks registry';
