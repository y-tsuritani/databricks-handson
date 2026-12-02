-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 03 テーブルとカラムにコメントをつける
-- MAGIC
-- MAGIC OntoBricks はコメントを手がかりにクラスや関係を提案する。
-- MAGIC 他のテーブルを指すカラム（customerID など）には、参照先をコメントに書いている。
-- MAGIC 外部キー制約は宣言していないので、関係の手がかりはカラム名とこのコメントだけになる。
-- MAGIC
-- MAGIC カラム名は 02 の「確認 3」の結果と照らしてから実行する。存在しないカラムを指定するとエラーになる。

-- COMMAND ----------

-- sales_customers ---------------------------------------------------------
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

-- sales_franchises --------------------------------------------------------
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

-- sales_suppliers ---------------------------------------------------------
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

-- sales_transactions ------------------------------------------------------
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

-- media_customer_reviews --------------------------------------------------
COMMENT ON TABLE ontobricks_lab.bakehouse.media_customer_reviews IS
  'Customer reviews of franchise stores collected from media. One row per review.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.review IS 'Review text.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.franchiseID IS 'Store being reviewed. References sales_franchises.franchiseID.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.review_date IS 'Date of the review.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_customer_reviews.new_id IS 'Unique identifier of the review.';

-- COMMAND ----------

-- media_gold_reviews_chunked ----------------------------------------------
COMMENT ON TABLE ontobricks_lab.bakehouse.media_gold_reviews_chunked IS
  'Review text split into chunks for search. Derived from media_customer_reviews for processing, not a business entity.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.franchiseID IS 'Store being reviewed. References sales_franchises.franchiseID.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.review_date IS 'Date of the review.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.chunked_text IS 'A chunk of the review text.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.chunk_id IS 'Identifier of the chunk.';
COMMENT ON COLUMN ontobricks_lab.bakehouse.media_gold_reviews_chunked.review_uri IS 'URI of the original review.';
