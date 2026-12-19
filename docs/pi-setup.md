# Piのセットアップ

Pi 1.10.0、拡張、Chrome DevTools MCPを新しいLinuxまたはmacOSの端末にセットアップする。先に[リポジトリのセットアップ手順](../README.md#セットアップ手順)に従い、`dotkoke install` で初期設定を `~/.config/pi-bootstrap/` に展開する。

## 管理する設定

| dotfiles内のファイル | 配置先 | 内容 |
| --- | --- | --- |
| [`agent/settings.json`](../home/.config/pi-bootstrap/agent/settings.json) | `~/.pi/agent/settings.json` | 既定のモデル、表示設定、導入するパッケージ |
| [`agent/mcp.json`](../home/.config/pi-bootstrap/agent/mcp.json) | `~/.pi/agent/mcp.json` | Chrome DevTools MCPの起動設定 |
| [`agent/pi-fff.json`](../home/.config/pi-bootstrap/agent/pi-fff.json) | `~/.pi/agent/pi-fff.json` | `tools-and-ui` モード |
| [`agent/extensions/pi-context-view.json`](../home/.config/pi-bootstrap/agent/extensions/pi-context-view.json) | `~/.pi/agent/extensions/pi-context-view.json` | 自動プローブを無効化 |
| [`lens/config.json`](../home/.config/pi-bootstrap/lens/config.json) | `~/.pi-lens/config.json` | 自動整形、自動修正、LSPクイックフィックスを無効化 |

初期設定は `home/.config/pi-bootstrap/` に置く。Piはモデルの選択や変更履歴の既読状態を `settings.json` に書き込むため、`dotkoke` で展開した初期設定を各配置先に通常のファイルとしてコピーする。後で設定を共有するときは、反映したい項目をテンプレートに書き戻す。既存端末へ反映するときは、手元の変更と差分を確認してから反映する。パッケージの公開版とGitコミットは `settings.json` で指定する。更新するときは確認済みの版やコミットに書き換える。 [Piの設定](https://docs.pi.dev/latest/configuration) · [Piのパッケージ](https://docs.pi.dev/latest/packages)

認証は端末ごとに行う。`auth.json`、`mcp-auth.json`、Claude Codeの認証情報は各クライアントが保存する。`trust.json` は端末ごとに信頼するプロジェクトを選ぶ。`models-store.json`、`npm/`、`git/`、`install/`、検索キャッシュ、診断ログは各端末で生成される。過去セッションや `pi-undo` の記録を移行したい場合は、作業内容を含むデータとして個別にバックアップする。 [Piの設定ディレクトリ](https://docs.pi.dev/latest/configuration#agent-directory) · [セッション形式](https://docs.pi.dev/latest/session-format)

## 新規端末での手順

### 1. 必要なコマンドを入れる

Node.jsのLTS版（22.19.0以上）、npmとnpx、Git 2.32以上、Bash、jq、ripgrep、Google Chromeの安定版を入れる。Pi本体はnpmでバージョンを指定してユーザー領域に入れる。`~/.local/bin` はシェルの `PATH` に加える。 [Piのインストール](https://docs.pi.dev/latest/quickstart#1-install-pi) · [Chrome DevTools MCPの要件](https://github.com/ChromeDevTools/chrome-devtools-mcp#requirements) · [pi-undoの要件](https://github.com/Ahm3tJ4f/pi-undo/blob/v1.0.0/README.md#requirements)

```sh
npm install -g --prefix "$HOME/.local" --ignore-scripts @earendil-works/pi-coding-agent@1.10.0
export PATH="$HOME/.local/bin:$PATH"
pi --version
```

Claude Code経由でもClaudeを使う場合は、Claude Codeの公式インストーラーでCLIを入れ、`claude --version` で確認する。 [Claude Codeのインストール](https://code.claude.com/docs/en/setup#install-claude-code)

### 2. Piの設定を配置する

```sh
mkdir -p "$HOME/.pi/agent" "$HOME/.pi-lens"
cp -RLn "$HOME/.config/pi-bootstrap/agent/." "$HOME/.pi/agent/"
cp -n "$HOME/.config/pi-bootstrap/lens/config.json" "$HOME/.pi-lens/config.json"
```

Chromeは安定版の標準位置から自動検出する。独自の場所に入れた端末では、`~/.pi/agent/mcp.json` の `chrome-devtools.args` に `--executable-path=/path/to/chrome` を追加する。 [Chrome起動オプション](https://developer.chrome.com/docs/devtools/agents/get-started/configuration/#browser-launch-options)

対話シェル用の拡張はPi 1.10.0の公式サンプルから取得する。 [interactive-shell.ts](https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/examples/extensions/interactive-shell.ts)

```sh
(
  set -e
  pi_shell_sample=$(mktemp)
  trap 'rm -f "$pi_shell_sample"' EXIT
  curl -fsSL -o "$pi_shell_sample" \
    https://raw.githubusercontent.com/earendil-works/pi/v1.10.0/packages/coding-agent/examples/extensions/interactive-shell.ts
  cp -n "$pi_shell_sample" "$HOME/.pi/agent/extensions/interactive-shell.ts"
)
```

### 3. 拡張を取得する

初回は `settings.json` の一覧を使って、パッケージを明示的にインストールする。

```sh
bash <<'EOF'
set -euo pipefail
jq -r '.packages[]' "$HOME/.config/pi-bootstrap/agent/settings.json" |
  while IFS= read -r package; do
    pi install "$package"
  done
pi list
EOF
```

npm 12で `@ast-grep/cli@0.51.3` の `postinstall` が保留と表示され、その版を確認して承認する場合は、Piが作成したnpmディレクトリで次を実行する。 [pi-lensのインストール補足](https://github.com/apmantza/pi-lens/blob/v4.6.2/docs/usage.md#install-notes) · [npmのスクリプト承認](https://docs.npmjs.com/cli/commands/npm-install-scripts/)

```sh
(
  cd "$HOME/.pi/agent/npm" &&
    npm install-scripts ls &&
    npm install-scripts approve --allow-scripts-pin '@ast-grep/cli' &&
    npm rebuild '@ast-grep/cli@0.51.3' --foreground-scripts &&
    ./node_modules/.bin/ast-grep --version
)
```

### 4. 端末で認証する

```sh
pi auth login openai-codex
```

Claude Code経由のモデルを使う場合は `claude auth login` を実行し、Pi内で `/claude-code-status` を確認する。GitHubのIssueやPRを `gh` で扱う場合は、GitHub CLIを入れて `gh auth login` を実行する。 [Piの認証コマンド](https://docs.pi.dev/latest/cli#credential-commands) · [pi-claude-codeの認証](https://github.com/earendil-works/pi-claude-code/blob/d5b5e04c314d3452d357174d16d10dda34daa2d2/README.md#login-and-logout) · [GitHub CLIの認証](https://cli.github.com/manual/gh_auth_login)

### 5. Piで確認する

1. `/model` で使用するOpenAI Codexモデルを確認する。
1. `/context`、`/lens-health`、`/fff-health` で拡張が応答することを確認する。
1. `/mcp` で `chrome-devtools` が接続済みになったら、Piに `list_pages` でChromeのページ一覧を確認するよう依頼する。
1. 対話シェルは `!i bash --noprofile --norc -i` で開き、`exit` でPiへ戻ることを確認する。

Chrome DevTools MCPはブラウザを使うツールが最初に呼ばれたときに、専用の一時プロファイルでChromeを起動する。 [Chrome DevTools MCPの動作確認](https://github.com/ChromeDevTools/chrome-devtools-mcp#your-first-prompt)
