# Tool services

`~/src/tool` 以下の常駐サービスを Nix で管理する。ジャンルごとにディレクトリを分けている:

| ジャンル | サービス |
|---|---|
| `web/` | fuka, gitea, linkding, penpot, pydio, startpage, vikunja |
| `media/` | jellyfin (madia_server) |
| `files/` | samba |
| `research/` | altero (zotero連携), rustxng (メタ検索) |
| `dev/` | color-dis-bot (flake input として取り込み) |

有効/無効は `modules/services/default.nix` で**サービス単位** (ディレクトリ単位では
ない) で指定する。外したいサービスはその import 行を削除して rebuild する。

## コンテナ管理

`lib/containers.nix` が `services.containerProjects.<project>.containers.<service>`
を受け取り、プロジェクトごとに launchd エージェントを生成する。
ログイン時と30分ごとに Colima の Docker に接続する。
`dependsOn` は起動順を指定し、`waitHealthy` は依存先が healthy になるまで最大180秒待つ。

初回は同名で Compose の project と service ラベルが一致するコンテナを順次置き換える。
各サービスに一時停止が発生するため、事前にデータをバックアップする。
ネットワークと名前付きボリュームは従来のプロジェクト接頭辞を付けて再利用する。
コンテナの書き込み層と匿名ボリュームの内容は引き継がない。
旧 Compose の自動起動と併用しない。

以降は起動引数や環境変数の変更時に再作成し、停止中なら起動する。
同じタグのイメージは自動更新しない。import を外しても既存コンテナは残る。
対象は `docker ps -a --filter label=nix.project=<project>` で確認できる。

## シークレット

`envFile` は実行時の変数展開に使い、`environmentFiles` はコンテナに渡す。
.env 内での変数展開は行わない。秘密値は Nix に直接書かない。

| サービス | .env | 必要な変数 |
|---|---|---|
| jellyfin | `~/src/tool/madia_server/.env` | PUID, PGID, TZ (既存) |
| linkding | `~/src/tool/linkding/.env` | LINKDING_SECRET 等 (既存) |
| altero | `~/src/tool/zotero/altero/.env` | ALTERO_DATABASE_URL (必須: 接続URL全体。パスワードのURL予約文字はパーセントエンコードし、db の raw POSTGRES_PASSWORD と同じ認証情報にする), POSTGRES_PASSWORD 等 (既存) |
| vikunja | `~/src/tool/vikunja/.env` | VIKUNJA_DB_PASSWORD, VIKUNJA_SERVICE_SECRET |
| pydio | `~/src/tool/pydio/.env` | MYSQL_ROOT_PASSWORD, MYSQL_PASSWORD |
| penpot | `~/src/tool/penpot/.env` | PENPOT_SECRET_KEY (version is pinned in `modules/services/web/penpot/default.nix`) |
| color-dis-bot | `~/src/tool/color_dis_bot/.env` | DISCORD_TOKEN (既存) |

## ログ

`~/Library/Logs/containers-<name>.log` (標準出力) と
`containers-<name>.err.log` (標準エラー)、bot は `color-dis-bot{,.err}.log`。

## fuka（風化）

zephyr では事前に非公開リポジトリを取得する。

```sh
git clone ssh://git@gitea_ssh.ns-siokon.f5.si:2222/crocus/fuka.git ~/src/tool/fuka
```

Cloudflare Tunnel 経由で https://fuka.siokon.net/ に公開する。接続先は http://127.0.0.1:50321/ 。DB は
`~/.local/share/fuka/letters.sqlite`、ログは `~/Library/Logs/fuka{,.err}.log`。
ソース更新後は `launchctl kickstart -k user/$(id -u)/org.nix-community.home.fuka` で再起動する。

## Startpage

`~/src/gitea/startpage` の `.env`、`data/`、`config/` を利用する。
初回は同ディレクトリで `docker build -t startpage-startpage:latest .` を実行する。
起動は Nix の launchd エージェントに任せ、Compose の up は実行しない。
動作確認先は http://127.0.0.1:8888/ 。
