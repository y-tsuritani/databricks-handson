-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 02 samples.bakehouse を自分のカタログにコピーする
-- MAGIC
-- MAGIC CTAS ではコメントや制約（主キー・外部キー）はコピーされない。
-- MAGIC オントロジーの生成前に、テーブル間の関係がどこにも宣言されていない状態になる。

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

-- 確認 1：6 テーブルの件数
SELECT 'sales_customers' AS table_name, COUNT(*) AS row_count FROM ontobricks_lab.bakehouse.sales_customers
UNION ALL SELECT 'sales_franchises', COUNT(*) FROM ontobricks_lab.bakehouse.sales_franchises
UNION ALL SELECT 'sales_suppliers', COUNT(*) FROM ontobricks_lab.bakehouse.sales_suppliers
UNION ALL SELECT 'sales_transactions', COUNT(*) FROM ontobricks_lab.bakehouse.sales_transactions
UNION ALL SELECT 'media_customer_reviews', COUNT(*) FROM ontobricks_lab.bakehouse.media_customer_reviews
UNION ALL SELECT 'media_gold_reviews_chunked', COUNT(*) FROM ontobricks_lab.bakehouse.media_gold_reviews_chunked;

-- COMMAND ----------

-- 確認 2：制約が 1 つもないこと（0 行になるはず）
SELECT table_name, constraint_name, constraint_type
FROM ontobricks_lab.information_schema.table_constraints
WHERE table_schema = 'bakehouse';

-- COMMAND ----------

-- 確認 3：カラム一覧（03_add_comments.sql のカラム名と照らす）
SELECT table_name, column_name, data_type
FROM ontobricks_lab.information_schema.columns
WHERE table_schema = 'bakehouse'
ORDER BY table_name, ordinal_position;
