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

ハンズオンは A → B → C の 3 段階です。このリポジトリで扱うのは「A. データの準備」で、B と C は OntoBricks 側で操作します。

```mermaid
flowchart LR
  A["<b>A. データの準備</b><br/>このリポジトリ<br/>手順 1〜4"]
  B["<b>B. デプロイ</b><br/>OntoBricks を<br/>App として動かす"]
  C["<b>C. 触る</b><br/>OntoBricks の画面<br/>生成 → マッピング → 探索"]
  A --> B --> C
```

図が表示されない環境（Databricks のファイル画面など）では、下の表で同じ流れを確認できます。

| 段階 | 手順 | 目的 | 場所 |
|---|---|---|---|
| A | 1. カタログを作る | ハンズオン用の入れ物を作り、このワークスペースだけに紐づける | 画面（下の「カタログを作る」） |
| A | 2. カタログの設定、スキーマと Volume | 自動クラスタリングを止め、データの置き場所と OntoBricks の保存場所を分けて用意する | [01_create_catalog](./notebooks/01_create_catalog.sql) |
| A | 3. bakehouse をコピーする | コメントをつけられるように、読み取り専用の samples を自分のカタログに写す | [02_copy_bakehouse](./notebooks/02_copy_bakehouse.sql) |
| A | 4. コメントをつける | OntoBricks がクラスや関係を提案するときの手がかりを与える | [03_add_comments](./notebooks/03_add_comments.sql) |
| B | 5. OntoBricks を取得する | 記事と同じバージョン・同じ設定で動かす | [scripts/prepare_ontobricks.sh](./scripts/prepare_ontobricks.sh)（下の「OntoBricks をデプロイする」） |
| B | 6. Lakebase を作る | OntoBricks の定義とグラフの保存先を用意する | OntoBricks 同梱のスクリプト |
| B | 7. デプロイする | OntoBricks を Databricks App として動かす | `make deploy` |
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

## OntoBricks をデプロイする

OntoBricks は [v0.9.4](https://github.com/databrickslabs/ontobricks/tree/v0.9.4) で確認しています。

### 必要なもの

| もの | 確認方法・入れ方 |
|---|---|
| Databricks CLI（0.250.0 以上） | `databricks -v` |
| CLI のプロファイル | `databricks auth login --host https://<workspace> --profile <PROFILE>` |
| `psql` | `brew install libpq && brew link --force libpq`（macOS）。Lakebase の権限設定で使われる |
| `python3`、`git`、`make` | |

### 5. OntoBricks を取得する

**目的**：記事と同じバージョンの OntoBricks を、このハンズオン用の設定で用意する。

**やること**：[scripts/prepare_ontobricks.sh](./scripts/prepare_ontobricks.sh) が、v0.9.4 を clone し、`scripts/deploy.config.sh` の 9 つの変数を書き換えて差分を表示する。書き換える値は「使うもの」の表と対応していて、個人ごとに変わるのはプロファイル名だけ。

環境変数や `.env` で渡さずにファイルを書き換えるのは、`make deploy` が最初に `REGISTRY_SCHEMA`・`LAKEBASE_*`・`WAREHOUSE_ID` などの環境変数を消してから、`deploy.config.sh` の値だけを使うため。`.env.example` は手元で動かす（`scripts/start.sh`）ための設定で、デプロイには使われない。

```bash
./ontobricks-lab/scripts/prepare_ontobricks.sh <PROFILE> ~/work/ontobricks
```

### 6. Lakebase を作る

**目的**：OntoBricks の定義（レジストリ）とナレッジグラフの保存先を用意する。

**やること**：OntoBricks 同梱の `setup-lakebase.sh` で、Lakebase インスタンス `ontobricks-lab`（最小サイズ CU_1）とデータベース `ontobricks_lab` を作る。

- Lakebase は画面の「New project」で作らない。ナレッジグラフのビルドで使う Synced Tables と互換性がないため、OntoBricks のドキュメントでスクリプトを使うよう指示されている
- 先頭の `DATABRICKS_CONFIG_PROFILE=<PROFILE>` は必須。スクリプトは `--profile` を読む前に、プロファイルを指定せずに認証を確認する。これがないと DEFAULT プロファイルが使われ、「Databricks CLI not authenticated」で止まることがある
- ここから Lakebase の課金が始まる。まず `--dry-run` で作られるものを確認する

```bash
cd ~/work/ontobricks

# 作られるものを確認する（何も作られない）
DATABRICKS_CONFIG_PROFILE=<PROFILE> ./scripts/bootstrap/setup-lakebase.sh \
  --name ontobricks-lab --capacity CU_1 --database ontobricks_lab --profile <PROFILE> --dry-run

# 問題なければ作る
DATABRICKS_CONFIG_PROFILE=<PROFILE> ./scripts/bootstrap/setup-lakebase.sh \
  --name ontobricks-lab --capacity CU_1 --database ontobricks_lab --profile <PROFILE>
```

### 7. デプロイする

**目的**：OntoBricks を Databricks App として動かす。

**やること**：`make deploy` を実行する。App が 2 つ作られる（本体 `ontobricks-lab` と MCP サーバー `mcp-ontobricks-lab`）。App のサービスプリンシパルへの権限付与と、Lakebase の初期設定も自動で行われる。

```bash
cd ~/work/ontobricks
make deploy
```

このハンズオンでは MCP サーバーを使わないので、デプロイ後に `mcp-ontobricks-lab` は Apps の画面から止めておく。

## 片付け

App と Lakebase は、動かしている間ずっと課金される。終わったら止めるか削除する。

1. Apps の画面で `ontobricks-lab` と `mcp-ontobricks-lab` を止める、または削除する
2. Lakebase のインスタンス `ontobricks-lab` を止める、または削除する
3. カタログを削除する

   ```sql
   DROP CATALOG ontobricks_lab CASCADE;
   ```
