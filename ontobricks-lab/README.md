# ontobricks-lab

[OntoBricks](https://github.com/databrickslabs/ontobricks)（Databricks Labs）で、`samples.bakehouse` のテーブルからオントロジーを作るハンズオンです。

## 使うもの

| 対象 | 名前 |
|---|---|
| カタログ | `ontobricks_lab` |
| スキーマ（データ） | `ontobricks_lab.bakehouse` |
| スキーマ（App 用） | `ontobricks_lab.app` |
| UC Volume | `ontobricks_lab.app.registry` |
| Lakebase | `ontobricks-lab` |
| Databricks App | `ontobricks-lab` |
| SQL Warehouse | 既存のサーバーレス Warehouse |

## 全体の流れ

このリポジトリで扱うのは「A. データの準備」です。B と C は OntoBricks の画面で操作します。

```mermaid
flowchart TD
  subgraph A["A. データの準備（このリポジトリ）"]
    A1["1. カタログを作る<br/>画面"]
    A2["2. スキーマと Volume を作る<br/>01_create_catalog"]
    A3["3. samples.bakehouse をコピーする<br/>02_copy_bakehouse"]
    A4["4. コメントをつける<br/>03_add_comments"]
    A1 --> A2 --> A3 --> A4
  end

  subgraph B["B. OntoBricks のデプロイ"]
    B1["Databricks App としてデプロイ<br/>（Lakebase・Volume・LLM を設定）"]
  end

  subgraph C["C. OntoBricks で触る（画面）"]
    C1["メタデータの取り込み"]
    C2["オントロジーの生成（Wizard）"]
    C3["マッピング（Auto-Map）"]
    C4["ナレッジグラフのビルド"]
    C5["推論（Reason）"]
    C6["探索（Explorer）"]
    C1 --> C2 --> C3 --> C4 --> C5 --> C6
  end

  A4 --> B1 --> C1
```

| 段階 | 手順 | 目的 | 場所 |
|---|---|---|---|
| A | 1. カタログを作る | ハンズオン用の入れ物を作り、このワークスペースだけに紐づける | 画面（下の「カタログを作る」） |
| A | 2. スキーマと Volume を作る | データの置き場所と、OntoBricks の保存場所を分けて用意する | [01_create_catalog](./notebooks/01_create_catalog.sql) |
| A | 3. bakehouse をコピーする | コメントをつけられるように、読み取り専用の samples を自分のカタログに写す | [02_copy_bakehouse](./notebooks/02_copy_bakehouse.sql) |
| A | 4. コメントをつける | OntoBricks がクラスや関係を提案するときの手がかりを与える | [03_add_comments](./notebooks/03_add_comments.sql) |
| B | デプロイ | OntoBricks を自分のワークスペースで動かす | [OntoBricks の README](https://github.com/databrickslabs/ontobricks) |
| C | 取り込み〜探索 | テーブルからオントロジーとナレッジグラフを作り、たどってみる | OntoBricks の画面 |

`notebooks/` のファイルは Databricks のノートブック形式（ソース形式の SQL）です。このリポジトリをワークスペースの Git フォルダとして取り込むと、ノートブックとして開けます。サーバーレスか SQL Warehouse につないで、番号順に実行します。各ノートブックは、セルごとに「目的 → やること → SQL」の順で書いています。

## カタログを作る

カタログは Catalog Explorer の画面から作ります。

### なぜ SQL で作らないか

アカウントで Default Storage が有効で、メタストアに保存先（storage root）がない場合、`CREATE CATALOG` は次のエラーで失敗します。カタログがすでにあっても、`IF NOT EXISTS` をつけても同じです。

```text
INVALID_STATE.UC_METASTORE_STORAGE_ROOT_URL_NOT_FOUND_WITH_DEFAULT_STORAGE
Metastore storage root URL does not exist. Default Storage is enabled in your account.
You can use the UI to create a new catalog using Default Storage, or please provide a storage location for the catalog.
```

画面から保存先を空にして作っても、同じエラーになりました。そのため、保存先に External location を指定して作ります。

### 作成

1. 左のメニューの「Catalog」を開き、右上の「Create」から「Create a catalog」を選ぶ
2. 「Create a new catalog」で次のように入力し、「Create」を押す

   | 項目 | 値 |
   |---|---|
   | Catalog name | `ontobricks_lab` |
   | Type | Standard |
   | Storage location（左） | 自分の External location（例：`private_sandbox`） |
   | Storage location（右、sub/path） | `ontobricks_lab` |

   別の用途の External location は選ばない。ハンズオンのデータが混ざるため。

### アクセスの設定（Configure catalog）

作成すると「Configure catalog」の画面に進むので、Step 1「Access」を確認します。

- **Workspaces**：「All workspaces have access」のチェックが外れていて、このワークスペースだけが「Read & Write」で割り当てられていることを確認する。外れていなければ外して、「Assign to workspaces」でこのワークスペースを割り当てる。これで、ほかのワークスペースからはカタログが見えなくなる（`ISOLATED`）
- **Owner**：自分になっていることを確認する
- **Privileges**：「All account users」に `BROWSE` が最初から付いている。BROWSE はテーブル名やコメントなどのメタデータが見えるだけで、データは読めない。気になる場合は、その行を選んで「Revoke」する。SQL なら次の 1 行で外せる

  ```sql
  REVOKE BROWSE ON CATALOG ontobricks_lab FROM `account users`;
  ```

Step 2「Metadata」は入力しなくてかまいません。

### 補足：CLI でワークスペースに紐づける場合

画面の Workspaces の設定と同じことを CLI で行う場合です（カタログのオーナーかメタストア管理者が実行する）。

```bash
# 1. このワークスペースを読み書き可能で紐づける（先に紐づけてから ISOLATED にする）
databricks workspace-bindings update-bindings catalog ontobricks_lab \
  --json '{"add": [{"workspace_id": <WORKSPACE_ID>, "binding_type": "BINDING_TYPE_READ_WRITE"}]}' \
  --profile <PROFILE>

# 2. ISOLATED にする
databricks catalogs update ontobricks_lab --isolation-mode ISOLATED --profile <PROFILE>

# 3. 確認する
databricks catalogs get ontobricks_lab --profile <PROFILE>           # isolation_mode が ISOLATED
databricks workspace-bindings get-bindings catalog ontobricks_lab --profile <PROFILE>
```

`<WORKSPACE_ID>` は、ワークスペースの URL の `o=` の後ろの数字です。

## 片付け

```sql
DROP CATALOG ontobricks_lab CASCADE;
```

App と Lakebase は、それぞれの画面から停止または削除します。
