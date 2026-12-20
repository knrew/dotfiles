# dotfiles

個人用dotfiles．
管理は[dotkoke](https://github.com/knrew/dotkoke)を通じて行われる．

## 構成

$HOME以下(の管理対象となるファイル)を`dotfiles/home/`以下に再現する(例: `~/.zshrc`->`dotfiles/home/.zshrc`)．
$HOME側にはシンボリックリンクのみを置き，実体は`dotfiles/home/`に置く．

## セットアップ手順

[dotkoke](https://github.com/knrew/dotkoke)をインストールする．

dotfilesをクローンする．

```sh
git clone git@github.com:knrew/dotfiles.git .dotfiles
```

既存ファイルのバックアップ用ディレクトリを作成する．

```sh
mkdir -p ~/.backup_dotfiles/
```

`dotkoke_config.toml`を複製し，環境に合わせて編集する．

```sh
cp ~/.dotfiles/home/.config/dotkoke/dotkoke_config_template.toml ~/.dotfiles/home/.config/dotkoke/dotkoke_config.toml
```

インストールする．
`dotfiles/home`以下のファイルが$HOMEに展開される．
初回はまだdotkoke_configが展開されていないのでconfigの指定が必要．

```sh
dotkoke install --config ~/.dotfiles/home/.config/dotkoke/dotkoke_config.toml
```

## TTY1のセッション選択（Arch Linux）

どの端末にも同じ設定ファイルを展開する。TTY1にログインすると、既定では `startx` が `~/.xinitrc` を通じてi3を起動する。X11とi3を使う端末では追加の設定は不要。

Waylandを使う端末では、`dotkoke install` の前に `~/.dotfiles/home/.config/zsh/.zprofile.local` を作り、次の1行を書く。このファイルはGitの管理対象外で、展開後は `~/.config/zsh/.zprofile.local` から編集できる。

```zsh
tty1_session=hyprland
```

| `tty1_session` | セッション | 起動コマンド |
| --- | --- | --- |
| `i3`（既定） | X11 + i3 | `startx` |
| `hyprland` | Wayland + Hyprland | `start-hyprland` |
| `niri` | Wayland + niri | `niri-session -l` |

変更は次回のTTY1ログインから有効になる。指定が無効な場合や起動コマンドが見つからない場合は、エラーを表示してシェルに残る。一時的に切り替えるには、セッションからログアウトし、`Ctrl+Alt+F2` でTTY2にログインして表のコマンドを実行する。

## Waylandセッション（Arch Linux）

Hyprland 0.57以降またはniriと、Waybar、Fuzzel、Mako、Swaylock、Swayidle、Swaybg、Fcitx5を使う。

Waylandを使う端末では、dotkokeで展開した後にユーザーサービスの定義を読み直す。初回のみ、未設定のサービスを有効にする。これらのサービスはsystemdのユーザー環境で `WAYLAND_DISPLAY` に値があるときだけ起動する。

```sh
systemctl --user daemon-reload
systemctl --user enable waybar.service swayidle.service mako.service swaybg.service
```

- Hyprlandを終了するには `Super+Shift+Esc` または電源メニューの Log out を使う。
- Bluetoothとネットワークのトレイアイコンには `blueman` と `network-manager-applet` を使う。
- 電源メニューはWaybarの右端または `Super+Shift+E` で開く。アイドル時には15分で画面を消灯し、30分でロックする。
- Hyprlandで画面共有を使う場合は `xdg-desktop-portal-hyprland` を追加する。

### Hyprlandのスクリーンショットと録画

静止画には `grim`、範囲選択には `slurp`、クリップボードへのコピーには `wl-clipboard`、録画には `wf-recorder` を使う。

| 撮影範囲 | スクリーンショット | 録画の開始・停止 |
| --- | --- | --- |
| フォーカス中のモニター全体 | `Super+Print` / `Super+\` | `Super+Backspace` |
| 範囲選択 | `Super+Shift+Print` / `Super+Shift+\` | `Super+Shift+Backspace` |
| フォーカス中のウィンドウ | `Super+Ctrl+Print` / `Super+Ctrl+\` | `Super+Ctrl+Backspace` |

- 静止画は `~/Pictures/screenshots/` にPNGを保存し、画像をクリップボードにもコピーする。
- 録画中はどの録画キーでも停止できる。映像のみのMP4を `~/Videos/recordings/` に保存し、停止時にファイルのURIをクリップボードへコピーする。
- 範囲録画は1台のモニター内で行う。ウィンドウ録画は開始時の位置に固定され、窓を動かしても録画範囲は移動しない。

## 運用ルール

- 新しいファイルの作成は，`.dotfiles/home/`以下で行う．$HOME以下に直接ファイル作成は行わない．ファイルを作成した場合，`dotkoke install`により展開する．
  - 直接作成した場合や，あとから管理対象に加えることになったファイルは`dotkoke add <PATH>`コマンドによって行う．
- (管理対象の)ファイルの削除には`dotkoke remove <PATH>`によって行う．`rm`コマンドを使った直接的な削除は行わないこと．
- 管理対象のファイルは`dotfiles/home/`以下のみ．その外側にファイルを置くこともできるが，$HOMEには展開されない．
