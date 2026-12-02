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

## 手順

`notebooks/` のファイルは Databricks のノートブック形式（ソース形式の SQL）です。このリポジトリをワークスペースの Git フォルダとして取り込むと、ノートブックとして開けます。サーバーレスか SQL Warehouse につないで、番号順に実行します。

1. [01_create_catalog](./notebooks/01_create_catalog.sql)：カタログ・スキーマ・Volume を作る
   - Default Storage が有効なアカウントでメタストアに保存先がない場合、SQL ではカタログを作れない。カタログだけ Catalog Explorer の「Create catalog」から Default Storage を選んで作り、ノートブックを実行し直す
2. カタログをこのワークスペースだけに紐づける（下の節）
3. [02_copy_bakehouse](./notebooks/02_copy_bakehouse.sql)：`samples.bakehouse` を自分のカタログにコピーする（samples は読み取り専用で、コメントをつけられないため）
4. [03_add_comments](./notebooks/03_add_comments.sql)：テーブルとカラムにコメントをつける

そのあと OntoBricks を自分のワークスペースにデプロイします。手順は [OntoBricks の README](https://github.com/databrickslabs/ontobricks) を参照してください。

## カタログをワークスペースに紐づける

Unity Catalog のカタログは、作った直後は同じメタストアにつながるすべてのワークスペースから見える状態（`OPEN`）です。このハンズオンのワークスペースからだけ使えるように、`ISOLATED` にします。

画面で行う場合：Catalog Explorer でカタログを開き、「Workspaces」タブで「All workspaces have access」を外し、このワークスペースを割り当てる。

CLI で行う場合（カタログのオーナーかメタストア管理者が実行する）：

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
