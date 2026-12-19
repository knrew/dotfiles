# Piのセットアップ

Pi 1.10.0、拡張、Chrome DevTools MCPを新しいLinuxまたはmacOSの端末にセットアップする。先に[リポジトリのセットアップ手順](../README.md#セットアップ手順)に従い、`dotkoke install` で `~/.pi/agent/` と `~/.pi-lens/` に設定ファイルへのリンクを作る。

## 管理する設定

| dotfiles内のファイル | 配置先 | 内容 |
| --- | --- | --- |
| [`home/.pi/agent/settings.json`](../home/.pi/agent/settings.json) | `~/.pi/agent/settings.json` | 既定のモデル、表示設定、導入するパッケージ |
| [`home/.pi/agent/mcp.json`](../home/.pi/agent/mcp.json) | `~/.pi/agent/mcp.json` | Chrome DevTools MCPの起動設定 |
| [`home/.pi/agent/pi-fff.json`](../home/.pi/agent/pi-fff.json) | `~/.pi/agent/pi-fff.json` | `tools-and-ui` モード |
| [`home/.pi/agent/extensions/pi-context-view.json`](../home/.pi/agent/extensions/pi-context-view.json) | `~/.pi/agent/extensions/pi-context-view.json` | 自動プローブを無効化 |
| [`home/.pi-lens/config.json`](../home/.pi-lens/config.json) | `~/.pi-lens/config.json` | 自動整形、自動修正、LSPクイックフィックスを無効化 |

Piでモデルを選んだり拡張を追加したりすると、`settings.json` への書き込みがdotfilesに反映される。変更履歴の既読状態も同じファイルに記録されるので、共有する項目をコミット前に確認する。パッケージの更新では、確認済みの公開版またはGitコミットを `settings.json` に指定する。 [Piの設定](https://docs.pi.dev/latest/configuration) · [Piのパッケージ](https://docs.pi.dev/latest/packages)

Piをすでに使っている端末では、`dotkoke install` に `--dry-run` を付けて、置き換わるファイルを確認する。`dotkoke install` が既存ファイルをバックアップしたら、引き継ぎたい項目をdotfilesの設定に反映する。`mcp.json` に追加するサーバーの認証情報は、環境変数やサーバーが対応する認証機能で渡す。

認証は端末ごとに行う。`auth.json`、`mcp-auth.json`、Claude Codeの認証情報は各クライアントが保存する。`trust.json` は端末ごとに信頼するプロジェクトを選ぶ。`models-store.json`、`npm/`、`git/`、`install/`、検索キャッシュ、診断ログは各端末で生成される。過去セッションや `pi-undo` の記録を移行したい場合は、作業内容を含むデータとして個別にバックアップする。 [Piの設定ディレクトリ](https://docs.pi.dev/latest/configuration#agent-directory) · [セッション形式](https://docs.pi.dev/latest/session-format)

## 新規端末での手順

### 1. 必要なコマンドを入れる

Node.jsのLTS版（22.19.0以上）、npmとnpx、Git 2.32以上、Bash、ripgrep、Google Chromeの安定版を入れる。Pi本体はnpmでバージョンを指定してユーザー領域に入れる。`~/.local/bin` はシェルの `PATH` に加える。 [Piのインストール](https://docs.pi.dev/latest/quickstart#1-install-pi) · [Chrome DevTools MCPの要件](https://github.com/ChromeDevTools/chrome-devtools-mcp#requirements) · [pi-undoの要件](https://github.com/Ahm3tJ4f/pi-undo/blob/v1.0.0/README.md#requirements)

```sh
npm install -g --prefix "$HOME/.local" --ignore-scripts @earendil-works/pi-coding-agent@1.10.0
export PATH="$HOME/.local/bin:$PATH"
pi --version
```

Claude Code経由でもClaudeを使う場合は、Claude Codeの公式インストーラーでCLIを入れ、`claude --version` で確認する。 [Claude Codeのインストール](https://code.claude.com/docs/en/setup#install-claude-code)

### 2. 端末で認証する

```sh
pi auth login openai-codex
```

Claude Code経由のモデルを使う場合は `claude auth login` を実行し、Pi内で `/claude-code-status` を確認する。GitHubのIssueやPRを `gh` で扱う場合は、GitHub CLIを入れて `gh auth login` を実行する。 [Piの認証コマンド](https://docs.pi.dev/latest/cli#credential-commands) · [pi-claude-codeの認証](https://github.com/earendil-works/pi-claude-code/blob/d5b5e04c314d3452d357174d16d10dda34daa2d2/README.md#login-and-logout) · [GitHub CLIの認証](https://cli.github.com/manual/gh_auth_login)

### 3. Piを起動して確認する

`pi` を起動すると、`settings.json` の `packages` にある未導入の拡張が、指定のnpm版またはGitコミットで自動的にインストールされる。取得に失敗した拡張は、次の起動時か `/reload` で再試行される。 [Pi 1.10.0のパッケージ管理](https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/packages.md#install-and-manage-packages)

1. `/model` で使用するOpenAI Codexモデルを確認する。
1. `/context`、`/lens-health`、`/fff-health` で拡張が応答することを確認する。
1. `/mcp` で `chrome-devtools` が接続済みになったら、Piに `list_pages` でChromeのページ一覧を確認するよう依頼する。

Chrome DevTools MCPはブラウザを使うツールが最初に呼ばれたときに、専用の一時プロファイルでChromeを起動する。安定版の標準位置から自動検出するので、Chromeを独自の場所に入れた端末では、`~/.pi/agent/mcp.json` の `mcpServers.chrome-devtools.args` に `--executable-path=/path/to/chrome` を追加する。配置先は端末固有のため、共有する差分からは外す。 [Chrome DevTools MCPの動作確認](https://github.com/ChromeDevTools/chrome-devtools-mcp#your-first-prompt) · [Chrome起動オプション](https://developer.chrome.com/docs/devtools/agents/get-started/configuration/#browser-launch-options)

初回起動時にnpm 12で `@ast-grep/cli@0.51.3` の `postinstall` が保留と表示され、その版を確認して承認する場合は、Piが作成したnpmディレクトリで次を実行する。 [pi-lensのインストール補足](https://github.com/apmantza/pi-lens/blob/v4.6.2/docs/usage.md#install-notes) · [npmのスクリプト承認](https://docs.npmjs.com/cli/commands/npm-install-scripts/)

```sh
(
  cd "$HOME/.pi/agent/npm" &&
    npm install-scripts ls &&
    npm install-scripts approve --allow-scripts-pin '@ast-grep/cli' &&
    npm rebuild '@ast-grep/cli@0.51.3' --foreground-scripts &&
    ./node_modules/.bin/ast-grep --version
)
```

## 対話シェルを使う場合

`!git status` のようなコマンドはPiの標準機能で実行できる。Piの画面から `!i bash -i` で対話シェルを開いたり、`!vim` でエディターを操作したりしたい場合は、Pi 1.10.0の公式サンプルを追加する。 [Piの端末コマンド](https://docs.pi.dev/latest/usage#run-a-terminal-command) · [interactive-shell.ts](https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/examples/extensions/interactive-shell.ts)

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

Piを起動済みなら `/reload` を実行する。`!i bash --noprofile --norc -i` で対話シェルを開き、`exit` でPiに戻ることを確認する。
