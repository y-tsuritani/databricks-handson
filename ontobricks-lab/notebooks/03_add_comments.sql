-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 03 テーブルとカラムにコメントをつける
-- MAGIC
-- MAGIC **全体の中での位置**：手順 4 / 4（README の「全体の流れ」を参照）
-- MAGIC
-- MAGIC | 手順 | 内容 | 場所 |
-- MAGIC |---|---|---|
-- MAGIC | 1 | カタログ `ontobricks_lab` を作る | 画面（README） |
-- MAGIC | 2 | スキーマと Volume を作る | 01_create_catalog |
-- MAGIC | 3 | `samples.bakehouse` をコピーする | 02_copy_bakehouse |
-- MAGIC | **4** | **テーブルとカラムにコメントをつける** | **このノートブック** |
-- MAGIC
-- MAGIC **前提**：手順 3 でテーブルをコピーし、3-4 のカラム一覧とこのノートブックのカラム名が合っていること。存在しないカラムを指定するとエラーになる。
-- MAGIC
-- MAGIC **目的**：OntoBricks は、テーブルとカラムのコメントを手がかりに、クラス・関係・属性を提案する。コメントがないと、名前だけから推測することになる。
-- MAGIC
-- MAGIC **やること**：6 テーブルそれぞれに、テーブルのコメントと全カラムのコメントをつける。書き方は次のとおり。
-- MAGIC
-- MAGIC - テーブル：何を表すか、1 行が何に当たるか
-- MAGIC - 他のテーブルを指すカラム（`customerID` など）：参照先を `References <テーブル>.<カラム>` と書く。外部キー制約は宣言していないので、関係の手がかりはカラム名とこのコメントだけになる
-- MAGIC - 加工用のテーブル（`media_gold_reviews_chunked`）：業務上のもの（business entity）ではないと書く。OntoBricks がクラス候補から外すかを見るため
-- MAGIC
-- MAGIC テーブル名とカラム名が英語なので、コメントも英語にしている。

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 4-1 sales_customers（顧客）
-- MAGIC
-- MAGIC 1 行が顧客 1 人。他のテーブルを指すカラムはない。

-- COMMAND ----------

COMMENT ON TABLE ontobricks_lab.bakehouse.sales_customers IS
  'Customers who buy products at bakery franchises. One row per customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.customerID IS 'Unique identifier of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.first_name IS 'First name of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.last_name IS 'Last name of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.email_address IS 'Email address of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.phone_number IS 'Phone number of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.address IS 'Street address of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.city IS 'City where the customer lives.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.state IS 'State or province where the customer lives.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.country IS 'Country where the customer lives.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.continent IS 'Continent where the customer lives.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.postal_zip_code IS 'Postal or ZIP code of the customer.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_customers.gender IS 'Gender of the customer.';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 4-2 sales_franchises（店舗）
-- MAGIC
-- MAGIC 1 行が店舗 1 つ。`supplierID` が仕入れ先（sales_suppliers）を指す。

-- COMMAND ----------

COMMENT ON TABLE ontobricks_lab.bakehouse.sales_franchises IS
  'Bakery franchise stores. One row per store.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.franchiseID IS 'Unique identifier of the franchise store.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.name IS 'Name of the franchise store.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.city IS 'City where the store is located.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.district IS 'District where the store is located.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.zipcode IS 'ZIP code of the store.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.country IS 'Country where the store is located.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.size IS 'Size category of the store.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.longitude IS 'Longitude of the store location.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.latitude IS 'Latitude of the store location.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_franchises.supplierID IS 'Supplier that delivers ingredients to this store. References sales_suppliers.supplierID.';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 4-3 sales_suppliers（仕入れ先）
-- MAGIC
-- MAGIC 1 行が仕入れ先 1 社。他のテーブルを指すカラムはない（店舗の側から指される）。

-- COMMAND ----------

COMMENT ON TABLE ontobricks_lab.bakehouse.sales_suppliers IS
  'Suppliers that deliver ingredients to franchise stores. One row per supplier.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.supplierID IS 'Unique identifier of the supplier.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.name IS 'Name of the supplier.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.ingredient IS 'Ingredient the supplier provides.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.continent IS 'Continent where the supplier is located.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.city IS 'City where the supplier is located.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.district IS 'District where the supplier is located.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.size IS 'Size category of the supplier.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.longitude IS 'Longitude of the supplier location.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.latitude IS 'Latitude of the supplier location.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_suppliers.approved IS 'Whether the supplier is approved.';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 4-4 sales_transactions（取引）
-- MAGIC
-- MAGIC 1 行が、顧客が店舗で 1 つの商品を買った取引 1 件。`customerID` が顧客を、`franchiseID` が店舗を指す。
-- MAGIC 顧客と店舗をつなぐテーブルなので、オントロジーでは「取引」というクラスになるか、「顧客が店舗で買った」という関係になるかが分かれどころ。

-- COMMAND ----------

COMMENT ON TABLE ontobricks_lab.bakehouse.sales_transactions IS
  'Purchases made by customers at franchise stores. One row per purchase of one product.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.transactionID IS 'Unique identifier of the transaction.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.customerID IS 'Customer who made the purchase. References sales_customers.customerID.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.franchiseID IS 'Store where the purchase was made. References sales_franchises.franchiseID.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.dateTime IS 'Date and time of the purchase.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.product IS 'Name of the product purchased.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.quantity IS 'Number of units purchased.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.unitPrice IS 'Price per unit.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.totalPrice IS 'Total price of the purchase (quantity x unitPrice).';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.paymentMethod IS 'Payment method used.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.sales_transactions.cardNumber IS 'Card number used for payment (sample data).';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 4-5 media_customer_reviews（レビュー）
-- MAGIC
-- MAGIC 1 行がレビュー 1 件。`franchiseID` がレビュー対象の店舗を指す。

-- COMMAND ----------

COMMENT ON TABLE ontobricks_lab.bakehouse.media_customer_reviews IS
  'Customer reviews of franchise stores collected from media. One row per review.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.review IS 'Review text.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.franchiseID IS 'Store being reviewed. References sales_franchises.franchiseID.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.review_date IS 'Date of the review.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.new_id IS 'Unique identifier of the review.';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## 4-6 media_gold_reviews_chunked（検索用に分割したレビュー）
-- MAGIC
-- MAGIC レビュー本文を検索用に分割した加工用のテーブル。業務上のものではないことをコメントに書き、OntoBricks がクラス候補から外すかを見る。

-- COMMAND ----------

COMMENT ON TABLE ontobricks_lab.bakehouse.media_gold_reviews_chunked IS
  'Review text split into chunks for search. Derived from media_customer_reviews for processing, not a business entity.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.franchiseID IS 'Store being reviewed. References sales_franchises.franchiseID.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.review_date IS 'Date of the review.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.chunked_text IS 'A chunk of the review text.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.chunk_id IS 'Identifier of the chunk.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.review_uri IS 'URI of the original review.';
