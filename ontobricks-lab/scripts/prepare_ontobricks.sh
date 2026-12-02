#!/usr/bin/env bash
# OntoBricks をバージョンを固定して取得し、このハンズオン用にデプロイ設定を書き換える。
#
# 目的：記事と同じバージョン・同じ設定で OntoBricks をデプロイできるようにする。
# やること：
#   1. OntoBricks の決まったバージョン（タグ）を clone する
#   2. scripts/deploy.config.sh のうち、このハンズオンで決めた変数だけを書き換える
#   3. 書き換えた差分を表示する
#
# 使い方：
#   ./prepare_ontobricks.sh <Databricks CLI のプロファイル名> [clone 先のディレクトリ]
#   例）./prepare_ontobricks.sh private-sandbox ~/work/ontobricks
#
# OntoBricks のバージョンを上げると、設定ファイルの変数名が変わる可能性がある。
# 書き換え対象の変数が見つからない場合は、何も書き換えずにエラーで止まる。

set -euo pipefail

PROFILE="${1:?使い方: $0 <Databricks CLI のプロファイル名> [clone 先のディレクトリ]}"
DEST="${2:-ontobricks}"

ONTOBRICKS_REPO="https://github.com/databrickslabs/ontobricks.git"
ONTOBRICKS_VERSION="v0.9.4"

# ── 1. 決まったバージョンを clone する ────────────────────────────────
if [[ -e "$DEST" ]]; then
  echo "エラー: $DEST はすでに存在します。別の clone 先を指定してください。" >&2
  exit 1
fi
git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$ONTOBRICKS_VERSION" "$ONTOBRICKS_REPO" "$DEST"
echo "OntoBricks $ONTOBRICKS_VERSION を $DEST に clone しました。"

# ── 2. デプロイ設定を書き換える ──────────────────────────────────────
# 値はハンズオンの README「使うもの」の表と対応している。
# プロファイル名以外は、同じ手順で進めれば変える必要はない。
CONFIG="$DEST/scripts/deploy.config.sh"

python3 - "$CONFIG" "$PROFILE" <<'PY'
import re
import sys

config_path, profile = sys.argv[1], sys.argv[2]

settings = {
    # App 名が ontobricks-lab、MCP の App 名が mcp-ontobricks-lab になる
    "DEFAULT_INSTANCE_ID": "${DEFAULT_INSTANCE_ID:-lab}",
    # Databricks CLI のプロファイル（個人ごとに違う）
    "DEFAULT_DATABRICKS_PROFILE": "${DEFAULT_DATABRICKS_PROFILE-" + profile + "}",
    # 空にすると Serverless Starter Warehouse を使う
    "DEFAULT_WAREHOUSE_ID": "",
    # Unity Catalog（README の手順 1・2 で作ったもの）
    "DEFAULT_REGISTRY_CATALOG": "ontobricks_lab",
    "DEFAULT_REGISTRY_SCHEMA": "app",
    # Lakebase（scripts/bootstrap/setup-lakebase.sh で作ったもの）
    "DEFAULT_LAKEBASE_PROJECT": "ontobricks-lab",
    "DEFAULT_LAKEBASE_BRANCH": "production",
    "DEFAULT_LAKEBASE_DATABASE": "ontobricks_lab",
    "DEFAULT_LAKEBASE_SCHEMA": "ontobricks_lab_registry",
}

with open(config_path, encoding="utf-8") as f:
    text = f.read()

for name, value in settings.items():
    pattern = re.compile(rf"^{name}=.*$", re.MULTILINE)
    matches = pattern.findall(text)
    if len(matches) != 1:
        sys.exit(f"エラー: {name} の行が {len(matches)} 個見つかりました（1 個のはず）。"
                 "OntoBricks のバージョンが想定と違う可能性があります。")
    text = pattern.sub(lambda _: f'{name}="{value}"', text)

with open(config_path, "w", encoding="utf-8") as f:
    f.write(text)
PY

# ── 3. 差分を表示する ────────────────────────────────────────────────
echo
echo "scripts/deploy.config.sh を次のように書き換えました。"
git -C "$DEST" --no-pager diff -- scripts/deploy.config.sh
