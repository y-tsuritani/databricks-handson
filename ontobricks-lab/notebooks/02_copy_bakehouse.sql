-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 02 samples.bakehouse を自分のカタログにコピーする
-- MAGIC
-- MAGIC **全体の中での位置**：手順 3 / 4（README の「全体の流れ」を参照）
-- MAGIC
-- MAGIC | 手順 | 内容 | 場所 |
-- MAGIC |---|---|---|
-- MAGIC | 1 | カタログ `ontobricks_lab` を作る | 画面（README） |
-- MAGIC | 2 | スキーマと Volume を作る | 01_create_catalog |
-- MAGIC | **3** | **`samples.bakehouse` をコピーする** | **このノートブック** |
-- MAGIC | 4 | テーブルとカラムにコメントをつける | 03_add_comments |
-- MAGIC
-- MAGIC **前提**：手順 2 で `ontobricks_lab.bakehouse` スキーマを作ってあること。

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 3-1 6 テーブルをコピーする
-- MAGIC
-- MAGIC **目的**：`samples.bakehouse` は読み取り専用で、コメントをつけられない。手順 4 でコメントをつけるために、自分のカタログにコピーする。
-- MAGIC
-- MAGIC **やること**：6 テーブルを CTAS（`CREATE TABLE ... AS SELECT`）でコピーする。
-- MAGIC
-- MAGIC CTAS では、コメントや制約（主キー・外部キー）はコピーされない。コピー直後は、テーブル同士の関係がどこにも宣言されていない状態になる。
-- MAGIC OntoBricks がこの状態から関係をどう推測するかを、あとで確かめる。

-- COMMAND ----------

CREATE OR REPLACE TABLE ontobricks_lab.bakehouse.sales_customers
  AS SELECT * FROM samples.bakehouse.sales_customers;

CREATE OR REPLACE TABLE ontobricks_lab.bakehouse.sales_franchises
  AS SELECT * FROM samples.bakehouse.sales_franchises;

CREATE OR REPLACE TABLE ontobricks_lab.bakehouse.sales_suppliers
  AS SELECT * FROM samples.bakehouse.sales_suppliers;

CREATE OR REPLACE TABLE ontobricks_lab.bakehouse.sales_transactions
  AS SELECT * FROM samples.bakehouse.sales_transactions;

CREATE OR REPLACE TABLE ontobricks_lab.bakehouse.media_customer_reviews
  AS SELECT * FROM samples.bakehouse.media_customer_reviews;

CREATE OR REPLACE TABLE ontobricks_lab.bakehouse.media_gold_reviews_chunked
  AS SELECT * FROM samples.bakehouse.media_gold_reviews_chunked;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 3-2 件数を確認する
-- MAGIC
-- MAGIC **目的**：6 テーブルとも漏れなくコピーできたかを確かめる。
-- MAGIC
-- MAGIC **やること**：テーブルごとの件数を 1 つの表にして出す。0 件のテーブルがなければよい。

-- COMMAND ----------

SELECT 'sales_customers' AS table_name, COUNT(*) AS row_count FROM ontobricks_lab.bakehouse.sales_customers
UNION ALL SELECT 'sales_franchises', COUNT(*) FROM ontobricks_lab.bakehouse.sales_franchises
UNION ALL SELECT 'sales_suppliers', COUNT(*) FROM ontobricks_lab.bakehouse.sales_suppliers
UNION ALL SELECT 'sales_transactions', COUNT(*) FROM ontobricks_lab.bakehouse.sales_transactions
UNION ALL SELECT 'media_customer_reviews', COUNT(*) FROM ontobricks_lab.bakehouse.media_customer_reviews
UNION ALL SELECT 'media_gold_reviews_chunked', COUNT(*) FROM ontobricks_lab.bakehouse.media_gold_reviews_chunked;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 3-3 制約がないことを確認する
-- MAGIC
-- MAGIC **目的**：テーブル同士の関係（外部キー）が宣言されていないことを確かめる。オントロジーの「関係」がどこから来るかを確かめるときの前提になる。
-- MAGIC
-- MAGIC **やること**：`information_schema.table_constraints` から、`bakehouse` スキーマの制約を探す。**0 行になるはず。**

-- COMMAND ----------

SELECT table_name, constraint_name, constraint_type
FROM ontobricks_lab.information_schema.table_constraints
WHERE table_schema = 'bakehouse';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 3-4 カラム一覧を確認する
-- MAGIC
-- MAGIC **目的**：手順 4（03_add_comments）でコメントをつけるカラムの名前を確かめる。
-- MAGIC
-- MAGIC **やること**：`information_schema.columns` から、テーブルごとのカラム名と型を出す。03_add_comments のカラム名と食い違っていたら、03 のほうを直す。

-- COMMAND ----------

SELECT table_name, column_name, data_type
FROM ontobricks_lab.information_schema.columns
WHERE table_schema = 'bakehouse'
ORDER BY table_name, ordinal_position;
