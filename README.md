# dotfiles

macOS、Linux、WSL用の個人dotfiles。XDG Base Directory仕様に準拠。

## セットアップ

### 新しいMacの場合（推奨）

まっさらなMacではコマンド1行でセットアップを開始できます。SSH鍵やghqは不要（HTTPSでクローンされます）:

```bash
curl -fsSL https://raw.githubusercontent.com/ishihama/dotfiles/main/bootstrap.sh | bash
```

`bootstrap.sh` が以下を自動で行います:

1. Xcode Command Line Toolsの確認（無ければインストーラを起動 → 完了後に再実行）
2. リポジトリを `~/repos/github.com/ishihama/dotfiles` にHTTPSクローン（ghq root / Git includeIf のパス構造に一致）
3. `init.sh` を実行（シンボリックリンク、Homebrew、パッケージ、oh-my-zsh、Git設定、追加ツール）

`init.sh` 中のGit設定は対話式です:
- GitHubユーザー名を入力
- 仕事用アカウントの有無を選択
- 名前、メール、SSH鍵パスを入力
- `.gitconfig.local`、`.gitconfig.personal`、`.gitconfig.work` が自動生成されます
- SSH鍵が無ければその場で生成（ssh-keygen）→ GitHubへの登録（gh ssh-key add）まで対話で完結
- Git設定済みでもSSH鍵が無い場合は、`./init.sh` 再実行で鍵の生成・登録だけ実行できます

Homebrew 7以降では、サードパーティtapのformula（`d-kuro/tap/gwq`、`sdkman/tap/sdkman-cli`）を `brew trust` するか1つずつ確認されます（デフォルトはNo、信頼済みのものは聞かれません）。信頼しなかったformulaは `brew bundle` でスキップされるので、後から入れる場合は `brew trust --formula <name>` してから `brew bundle` を再実行してください。

### 手動でクローンする場合

クローン先は `~/repos/github.com/{owner}/{repo}` 構造が必須です（ghq rootとGitの`includeIf`によるアカウント切替がこのパスに依存しています）:

```bash
# 1. リポジトリをクローン（新しいMacではSSH鍵が無いのでHTTPSで）
mkdir -p ~/repos/github.com/ishihama
git clone https://github.com/ishihama/dotfiles.git ~/repos/github.com/ishihama/dotfiles
cd ~/repos/github.com/ishihama/dotfiles

# セットアップ済み環境ならghqでもOK
# ghq get https://github.com/ishihama/dotfiles

# 2. init.shを実行
./init.sh

# 2a. ドライラン (変更のプレビュー)
./init.sh --dry-run
```

### Windows (WSL2)

Ubuntu 24.04 on WSL2 で動作確認しています。`bootstrap.sh` はmacOS専用（Xcode CLTの確認がある）なので、手動でクローンして `init.sh` を実行します:

```bash
# 1. 前提パッケージ (Linuxbrewのビルド依存 + ログインシェル用のzsh)
sudo apt update
sudo apt install -y build-essential procps curl file git zsh

# 2. クローンして実行（パス構造は上記「手動でクローンする場合」と同じ）
mkdir -p ~/repos/github.com/ishihama
git clone https://github.com/ishihama/dotfiles.git ~/repos/github.com/ishihama/dotfiles
cd ~/repos/github.com/ishihama/dotfiles
./init.sh

# 3. ログインシェルの変更を反映（WSLを再起動してもOK）
exec zsh -l
```

macOSとの違い:
- Homebrewは Linuxbrew（`/home/linuxbrew/.linuxbrew`）としてインストールされます。インストール時に `sudo` パスワードを聞かれます
- `Brewfile` の cask / mas / iOS系ツールはmacOS専用なのでスキップされます
- `init.sh` がログインシェルを `/usr/bin/zsh` に `chsh` します（パスワードを聞かれます）
- Rex の設定はリンクされません（Windows側のターミナルは下記の Windows Terminal + tmux を使用）
- Windows Terminal の設定は `init.sh` が自動で入れます（`scripts/setup/windows_terminal.sh`）。Windows Terminal は `\\wsl$` 越しのシンボリックリンクを読めないので、`.config/windows-terminal/settings.json`（dotfiles側の差分）を Windows 側の `settings.json` に `jq` でマージします。それ以外の設定（GUIで変えたもの含む）はそのまま残り、変更前の内容は `settings.json.backup.<日時>` に退避されます
  - 既定プロファイル「Ubuntu (tmux)」: 開くとWSLの tmux セッション `main` にアタッチ（macOSで Ghostty を使っていたときの構成と同じ）
  - Catppuccin Mocha / JetBrainsMono NF 11pt / 不透明度80% / 選択でコピー
  - macOS の Cmd+キー を Alt+キー に置き換え（Win+キーはOSが使っているため）: Alt+T=prefix, Alt+N=新規window, Alt+W=pane閉じる, Alt+1-9=window切替, Alt+H/J/K/L=pane移動, Alt+¥ / Alt+| =縦分割, Alt+- =横分割
  - フォントが未インストールなら winget（`DEVCOM.JetBrainsMonoNerdFont`、管理者権限のMSI）で入れるか確認されます
- `pbcopy` は `~/.local/bin/pbcopy`（→ `.config/shell/bin/wsl/pbcopy`）で、UTF-8 を UTF-16LE に変換して `clip.exe` に渡します。PATH上のスクリプトなのでtmuxのコピーモード（`y` / `Enter`）からもWindowsのクリップボードにコピーできます
- GUIアプリは WSLg が設定する `DISPLAY=:0` をそのまま使います（X Serverは不要）

### init.sh実行後の手動ステップ

SSH鍵の生成・GitHub登録は `init.sh` 中に対話で完結します（スキップした場合は `./init.sh` 再実行）。残りの手順:

```bash
# 1. シェルを再読み込み
exec zsh

# 2. Neovimを起動（初回はlazy.nvimがプラグイン自動インストール）
nvim

# 3. セットアップの検証
./scripts/validate.sh
```

SSH鍵を手動でセットアップする場合:

```bash
ssh-keygen -t ed25519 -C "personal@example.com" -f ~/.ssh/id_ed25519_personal
gh auth login
gh ssh-key add ~/.ssh/id_ed25519_personal.pub --title "$(hostname)-personal"
# 仕事用は gh auth login で再ログイン後に id_ed25519_work を同様に登録
```

任意の追加設定:

```bash
# atuin: シェル履歴をマシン間で同期する場合
atuin login

# masアプリ（Keynote等）: App Storeにサインイン後に再実行
brew bundle --file=Brewfile

# マシン固有の設定（どちらもgit管理外）
# ~/.zshrc.local      - APIキーなどの環境変数
# ~/.ssh/config.local - マシン固有のSSH設定
```

### Git設定の詳細

このdotfilesは複数GitHubアカウントに対応しています。ディレクトリパスに応じて自動的にユーザー情報とSSH鍵を切り替えます。

**自動セットアップ:** `./init.sh` 実行時に `.gitconfig.local` が存在しない場合、対話的にGit設定を作成します。手動で設定ファイルをコピー・編集する必要はありません。

**ファイル構成:**
- `.config/git/config` - 共通設定（git管理対象）
- `.config/git/message` - コミットメッセージテンプレート（git管理対象）
- `.config/git/ignore` - グローバルgitignore（git管理対象）
- `.gitconfig.local` - `includeIf`設定（git管理**外**、`init.sh`で自動生成）
- `.gitconfig.personal` / `.gitconfig.work` - 個人情報（git管理**外**、`init.sh`で自動生成）
- `.gitconfig.personal.example` / `.gitconfig.work.example` - テンプレート（git管理対象、参考用）

**ディレクトリ構造の推奨:**
```
~/repos/github.com/
  ├── ishihama/     # 個人用リポジトリ（.gitconfig.personalが適用される）
  │   └── dotfiles/
  └── work/         # 仕事用リポジトリ（.gitconfig.workが適用される）
      └── project/
```

**動作確認:**
```bash
# ishihamaディレクトリで
cd ~/repos/github.com/ishihama/dotfiles
git config user.email  # → 個人用メールアドレスが表示される

# workディレクトリで
cd ~/repos/github.com/work/project
git config user.email  # → 仕事用メールアドレスが表示される
```

## キーバインド

### シェル

| キー | 説明 |
|------|------|
| `Ctrl+R` | atuin履歴検索 |
| `Ctrl+G` | ghq + fzf + tmux (リポジトリ選択) |
| `Ctrl+X` `w` | gwq + fzf + tmux (worktree選択) |
| `Ctrl+X` `b` | git branch切り替え (fzf + preview) |
| `Ctrl+X` `f` | ファイル検索→nvimで開く (fd + fzf) |
| `Ctrl+X` `k` | プロセスkill (procs + fzf) |
| `lg` | lazygit起動 |
| `cheat` | チートシート表示 (コマンドラインに貼付) |

> `Ctrl+X` は押して離してから次のキーを押す (押しっぱなしだと `Ctrl+X Ctrl+W` になり別のバインド)。
> `^W`/`^B`/`^F`/`^K` は zsh 標準 (単語削除・カーソル移動・行末削除) のまま残してある。
> `Ctrl+R` は atuin が担当する。

### Rex (macOS)

macOSのターミナルは [Rex](https://www.superlogical.com/rex/docs)（libghosttyベースのターミナル + マルチプレクサ）。
tmuxは使わず、Rexのセッション / タブ / pane を tmux の session / window / pane の代わりに使う。
設定は `.config/rex/init.lua`（`~/.config/rex` にリンク）。変更後は `rex config reload` で反映（ファイル監視はしない）。

| キー | 説明 |
|------|------|
| `Cmd+T` / `Ctrl+T` | prefix (旧 tmux prefix。以下 `P`) |
| `Cmd+N` | 新規タブ |
| `Cmd+W` | pane閉じる (Rex既定) |
| `Cmd+1-9` | タブ切替 (Rex既定) |
| `Cmd+H/J/K/L` | pane移動 (vim風) |
| `Cmd+\` / `Cmd+¥` / `Cmd+\|` | 縦分割 |
| `Cmd+-` | 横分割 |
| `P` `g` | ghqのリポジトリを選んでセッションを開く (なければ `owner-repo` で作成) |
| `P` `w` | gwqのworktreeを選んでセッションを開く |
| `P` `s` / `P` `t` | セッション切替 |
| `P` `h/j/k/l` | pane移動 |
| `P` `H/J/K/L` | paneリサイズ。続けて `h/j/k/l` で調整、`=` で均等、`Esc`/`Enter` で終了 |
| `P` `c` / `P` `x` / `P` `z` | 新規タブ / pane閉じる / zoom |
| `P` `\|` / `P` `-` | 縦分割 / 横分割 |
| `P` `n` / `P` `p` / `P` `1-9` | 次 / 前 / 指定のタブ |
| `P` `a` | Activity (Claude Code等の作業中・入力待ちを一覧) |
| `P` `[` | コピーモード |
| `Ctrl+T` `Ctrl+T` | 端末に `Ctrl+T` を送る |
| `Cmd+Shift+P` | コマンドパレット (`Open ghq Repository…` 等もここから) |

Rexの既定から変えたキー: `Cmd+N`（新規セッション→新規タブ）、`Cmd+T`（新規タブ→prefix）、`Cmd+K`（セッション切替→pane移動。セッション切替は `P s`）、`Cmd+-`（文字縮小→横分割）、`Cmd+H`（macOSの「隠す」より優先）。

シェルの `Ctrl+G` / `Ctrl+X w` は Rex 内では tmux を入れ子にせず、選んだディレクトリに `cd` する。

**見た目の設定**は `init.lua` では指定できない（Rexの設定APIは現状キーバインドと Resume Rules のみ）。Rex の Settings (`Cmd+,`) で以下を設定する（旧 Ghostty 設定と同等）:
- Themes: Dark Theme を `Catppuccin Mocha`（一覧に無ければコマンドパレットの Import Theme File で Ghostty 形式のテーマを取り込む）
- Terminal: Font を `JetBrainsMono Nerd Font`（Brewfileの `font-jetbrains-mono-nerd-font`）、サイズ 14
- Terminal: Option Key を `sends_alt`、Copy on Selection を on

Rex は Homebrew cask が無いので、公式サイトの dmg からインストールする。

### Neovim

| キー | 説明 |
|------|------|
| `Space` | Leader キー |
| `Space+e` | ファイルツリー toggle |
| `Space+ff` | ファイル検索 (telescope) |
| `Space+fg` | grep検索 (telescope) |
| `Space+fb` | バッファ一覧 |
| `gd` | 定義へジャンプ |
| `gr` | 参照一覧 |
| `K` | ホバー情報 |
| `Space+ca` | コードアクション |
| `Space+rn` | リネーム |
| `gcc` | 行コメント toggle |
| `Tab` | 次のウィンドウ |
| `Shift+Tab` | 前のウィンドウ |

## tmux機能

> macOS では Rex を使うため tmux は起動しない。以下は Linux / WSL（および Rex 外で tmux を使う場合）の機能。

### ステータスバー

右側に以下を表示:
- セッション名
- Claude Code状態カウント (🔔入力待ち / ⚙作業中 / ✓待機)
- gitmux (ブランチ、変更状態)
- `C:XX%` - CPU使用率
- `M:XX%` - メモリ使用率
- バッテリー残量 (🔋放電中/⚡充電中)
- 日時

### Claude Code状態表示 (herdr風)

Claude Codeのhooksが各セッションの状態を `~/.local/state/claude/sessions/` に記録し、tmuxに表示する。

- **ステータスバー**: 状態別カウントを常時表示。hooks経由で即時更新
- **サイドバー** (`prefix+a`): 全Claudeセッションの状態・経過時間・最後のプロンプト (=何の作業か) を一覧表示。入力待ちのセッションは通知メッセージ、待機中のセッションは**Claudeの最後の返答** (=何と言って終わったか、トランスクリプトから抽出) も併記。同一tmuxセッション内に複数のClaudeがいる場合も `セッション名 window.pane` 表記で区別できる。最後のプロンプトが「続けて」のように短い場合はセッション最初のプロンプト (=本題) を表示する。開くとフォーカスがサイドバーに移り、数字キー `1-9` でそのClaudeのpaneにジャンプ (ジャンプ後サイドバーは自動で閉じる)、`i`→数字で詳細ポップアップ (cwd・ブランチ・プロンプト・直近の会話数行)、`q` または再度 `prefix+a` で閉じる
- **ジャンプ** (`prefix+u`): 最優先のClaudeセッション (🔔入力待ち優先) に一発で切り替え。サイドバーの数字キージャンプも同様。切り替え先の決め方:
  1. 対象セッションを表示中のクライアントがあれば、現在のクライアントをそのセッションに切り替え
  2. なければ、同じリポジトリ (worktree) の別セッションを表示中のクライアントを探し、そのクライアント側をセッション切り替え (1 worktree内に複数tmuxセッションを作る運用向け)
  3. どちらもなければ現在のクライアントでswitch-client
- **セッション切替** (`prefix+s`): fzfの一覧に状態グリフを表示
- **macOS通知**: Claudeが入力待ちになると通知センターに表示 (`CLAUDE_NOTIFY_DISABLED=1` で無効化)

状態の意味:
- 🔔 入力待ち (許可プロンプトなどでブロック中) — 対応が必要
- ⚙ 作業中 (プロンプト処理中)
- ✓ 待機 (応答完了、次の指示待ち)

herdrと違い画面パースではなくhooksベースなので、状態検知は正確。

## ghq + fzf + tmux ワークフロー

`Ctrl+G`でリポジトリ選択してtmuxセッションを作成/アタッチ。

### 初回セットアップ

```bash
# ghqでリポジトリを取得（例: Anthropicのclaude-codeリポジトリ）
ghq get https://github.com/anthropics/claude-code

# Ctrl+Gを押して、リポジトリを選択 → tmuxセッションに入る！
```

### 日常の使い方

1. `Ctrl+G`を押す
2. fzfでリポジトリを選択
3. リポジトリ名のtmuxセッションが自動作成される（既存なら切り替え）

### 動作

| 状況 | 動作 |
|------|------|
| tmux外 | 新規セッション作成 or 既存にアタッチ |
| tmux内 | 新規セッション作成 or 既存に切り替え |
| fzfキャンセル | 何もしない |

セッション名はリポジトリのbasename（`.`は`-`に置換）。

## gwq + fzf + tmux ワークフロー

`Ctrl+X w`でworktree選択して並行開発用のtmuxセッションを作成/切り替え。

gwqは`./init.sh`実行時に`brew bundle`でインストールされる。

### 使い方

1. `Ctrl+X w`を押す
2. fzfでworktreeを選択（プレビューで最近のコミット表示）
3. `{リポジトリ}-{ブランチ}`名のtmuxセッションが自動作成される（既存なら切り替え）

### なぜWorktree？

- **並行開発**: stashなしで複数ブランチを同時に作業
- **複数Claude Code**: 異なるブランチで同時にClaude Codeを実行
- **素早いコンテキスト切り替え**: 各worktreeは完全な作業コピー

### 典型的なワークフロー

```bash
# 新機能を開始
gwq add -b feature/login

# 別の機能も並行して開始
gwq add -b feature/signup

# Ctrl+X w で切り替え
# それぞれ独自のtmuxセッションでフルコンテキスト維持

# 完了したらクリーンアップ
gwq remove feature/login
```

### 動作

| 状況 | 動作 |
|------|------|
| tmux外 | 新規セッション作成 or 既存にアタッチ |
| tmux内 | 新規セッション作成 or 既存に切り替え |
| fzfキャンセル | 何もしない |

セッション名は`{リポジトリ}-{ブランチ}`（`.`と`/`は`-`に置換）。

## 便利キーバインド

日常の開発を効率化するfzf連携キーバインド。

### Ctrl+X b: git branch切り替え

ローカルブランチをfzfで選択してcheckout。プレビューでコミット履歴を確認できる。

```bash
# Ctrl+X b を押す → ブランチ一覧が表示
# 選択するとそのブランチにcheckout
# プレビューで各ブランチの最新コミットを確認
```

### Ctrl+X f: ファイル検索→nvimで開く

fd + fzf + batでファイルを検索。プレビューでシンタックスハイライト付きの内容を確認してnvimで開く。

```bash
# Ctrl+X f を押す → ファイル一覧が表示
# 選択するとnvimで開く
# プレビューでファイル内容を確認（bat使用）
```

### Ctrl+X k: プロセスkill

procsでプロセス一覧を表示、fzfで選択してkill。

```bash
# Ctrl+X k を押す → プロセス一覧が表示
# 選択するとkill -9で終了
# プレビューでプロセスツリーを確認
```

### lg: lazygit

lazygitをすぐ起動できるエイリアス。

```bash
lg    # lazygit起動
```

## gh-fzf: GitHub CLI + Fuzzy Finder

`gh`コマンドをfzfでラップしてPR/Issue/Actionsを高速ナビゲーション。

```bash
gh fzf pr          # PRをfzfで閲覧、checkout/merge/view
gh fzf issue       # Issueをfzfで閲覧
gh fzf run         # GitHub Actionsの実行を閲覧
gh fzf release     # リリースを閲覧
```

## gwq: Git Worktree Manager

並行開発用のworktree管理（複数Claude Codeインスタンスに最適）。

```bash
gwq add -b feature/login   # 新ブランチでworktree作成
gwq list                    # 全worktree一覧
gwq status                  # 全worktreeのstatus確認
cd $(gwq get login)         # worktreeにジャンプ
gwq remove feature/old      # worktree削除
```

## モダンCLIツール

従来のコマンドをUXの良いモダンな代替ツールにエイリアス。

### ファイル操作

| エイリアス | ツール | 置換対象 | 特徴 |
|------------|--------|----------|------|
| `ls` | eza | ls | アイコン、カラー、Git連携 |
| `ll` | eza -la | ls -la | Git status付きロングフォーマット |
| `la` | eza -a | ls -a | 隠しファイル表示 |
| `lt` | eza --tree | tree | アイコン付きツリー表示 |
| `cat` | bat | cat | シンタックスハイライト、行番号 |
| `find` | fd | find | 直感的な構文、高速、.gitignore対応 |
| `grep` | ripgrep (rg) | grep | 超高速、.gitignore対応 |

```bash
# eza例
ll                      # Git status付きリスト (M=modified, N=new)
lt -L 2                 # ツリー表示、深さ2

# bat例
bat README.md           # シンタックスハイライト表示
bat -l json data.txt    # JSON強制ハイライト
bat --diff file.txt     # git diff表示

# fd例
fd pattern              # パターンにマッチするファイル検索
fd -e js                # 全.jsファイル検索
fd -H pattern           # 隠しファイルも含む

# ripgrep例
rg "TODO"               # カレントディレクトリでTODO検索
rg -i "error" -g "*.log"  # 大文字小文字無視、.logファイルのみ
rg -C 3 "function"      # 前後3行のコンテキスト表示
```

### システム監視

| エイリアス | ツール | 置換対象 | 特徴 |
|------------|--------|----------|------|
| `ps` | procs | ps | カラフル、ツリー表示、watchモード |
| `top` | btop | top/htop | 美しいリソースモニター |
| `du` | dust | du | 直感的なディスク使用量表示 |
| `df` | duf | df | カラフルな空き容量表示 |

```bash
# procs例
ps                      # カラー付きプロセスリスト
procs --tree            # プロセスツリー表示
procs --watch           # 自動更新モード
procs zsh               # 名前でフィルタ

# dust例
dust                    # カレントディレクトリのディスク使用量
dust -d 2               # 深さ2まで
dust -r                 # 逆順（最大が最後）

# duf例
duf                     # 全マウントファイルシステム
duf /home               # 特定パスのみ
```

### テキスト処理

| エイリアス | ツール | 置換対象 | 特徴 |
|------------|--------|----------|------|
| `sed` | sd | sed | 直感的な構文、エスケープ地獄なし |
| `http` | xh | curl/httpie | カラフル出力、簡単な構文 |

```bash
# sd例
sd 'before' 'after' file.txt       # ファイル内置換
sd -F 'exact.match' 'new' file     # リテラル文字列（正規表現なし）
echo "hello" | sd 'ell' 'ipp'      # パイプ使用

# xh例
xh httpbin.org/get                 # GETリクエスト
xh POST api.example.com data=value # JSONでPOST
xh -d https://example.com/file     # ファイルダウンロード
```

### ナビゲーション & 履歴

| ツール | 置換対象 | 特徴 |
|--------|----------|------|
| zoxide | cd | 習慣を学習、`z foo`で~/projects/fooにジャンプ |
| atuin | history | SQLiteバックエンド、マシン間同期、ファジー検索 |
| fzf | - | 何でもファジーファインダー |

```bash
# zoxide例
z dotfiles              # "dotfiles"に最も頻繁にマッチするパスにジャンプ
z foo bar               # "foo"と"bar"にマッチするパスにジャンプ
zi                      # fzfでインタラクティブ選択

# atuin例
# Ctrl+Rでatuin検索（atuin initで設定済み）
atuin search "git"      # 履歴から"git"を検索
atuin stats             # シェル使用統計を表示

# fzf例
nvim $(fzf)              # fzfで選択したファイルを開く
kill -9 $(ps aux | fzf | awk '{print $2}')  # fzfでプロセスをkill
```

### Gitツール

| ツール | 用途 | 特徴 |
|--------|------|------|
| lazygit | Git TUI | キーボードでstage、commit、rebase、merge |
| delta | Git diff | シンタックスハイライト、行番号、サイドバイサイド |
| gh | GitHub CLI | ターミナルからPR、Issue、Actions |
| gh-fzf | gh + fzf | PRやIssue、runをファジー検索 |
| ghq | リポジトリ管理 | ~/repos配下にリポジトリを整理 |
| gwq | Worktree管理 | 並行ブランチ開発 |

```bash
# lazygit
lazygit                 # 現在のリポジトリでTUIを開く

# delta (.gitconfigでgit diffが自動使用)
git diff                # シンタックスハイライト付きの美しいdiff

# gh例
gh pr create            # PR作成
gh pr checkout 123      # PR #123をチェックアウト
gh issue list           # Issue一覧

# gh-fzf例
gh fzf pr               # PRをファジー検索して操作
gh fzf issue            # Issueをファジー検索
gh fzf run              # Actions runをファジー検索

# ghq例
ghq get anthropics/claude-code  # 例: ~/repos/github.com/anthropics/claude-codeにクローン
ghq list                # 全リポジトリ一覧
ghq root                # ルートディレクトリを表示

# gwq例
gwq add -b feature/x    # 新ブランチ用worktree作成
gwq list                # 全worktree一覧
gwq status              # 全worktreeのgit status
```

### Tips

**ツールを組み合わせたパワーワークフロー:**

```bash
# ファイルを検索して編集
nvim $(fd -e ts | fzf)

# 検索結果を開く
rg -l "TODO" | fzf | xargs nvim

# fzfでgit log
git log --oneline | fzf --preview 'git show {1}'

# インタラクティブにプロセスをkill
procs | fzf | awk '{print $1}' | xargs kill
```

## Claude Code設定

`~/.claude/settings.json`を管理。APIキーは含まれていないので、別途設定が必要。

### 設定内容

- **model**: デフォルトモデル (opus)
- **language**: 応答言語 (日本語)
- **permissions**: 自動許可/拒否するコマンド
- **statusLine**: ccusageでトークン使用量表示
- **hooks**: 完了時にサウンド再生

### APIキーの設定

`~/.zshrc.local`に記載（gitignore対象）:

```bash
# ~/.zshrc.local
export ANTHROPIC_API_KEY="sk-ant-..."
```

## 構成

```
dotfiles/
├── .zshrc                       # 薄いローダー (~26行, .config/shell/をsource)
├── .zshrc.{osx,linux,wsl}      # プラットフォーム固有設定
├── .editorconfig                # エディタ設定 (XDG非対応のため$HOME)
│
├── .config/
│   ├── shell/                   # シェルモジュール (.zshrcからsource)
│   │   ├── env.sh              # 環境変数 + PATH + ツール初期化
│   │   ├── aliases.sh          # モダンCLIツールエイリアス
│   │   ├── ghq-tmux.sh         # ghq+fzf+tmux連携
│   │   ├── gwq-tmux.sh         # gwq+fzf+tmux連携 + session-fzf
│   │   ├── gwq-wrapper.sh      # gwqラッパー関数
│   │   ├── fzf-widgets.sh      # fzfウィジェット (history/branch/file/kill)
│   │   ├── memo.sh             # memo関数
│   │   ├── completions.sh      # CLI補完生成
│   │   ├── platform.sh         # OS判定 + SDKMAN
│   │   └── cheat.sh            # チートシート関数
│   ├── git/                     # Git設定 (XDGネイティブ)
│   │   ├── config              # メインgit設定
│   │   ├── message             # コミットメッセージテンプレート
│   │   └── ignore              # グローバルgitignore
│   ├── tmux/                    # tmux設定 (XDGネイティブ 3.2+)
│   │   └── tmux.conf
│   ├── mise/                    # miseバージョンマネージャ (XDGネイティブ)
│   │   └── config.toml
│   ├── gitmux/                  # gitmux (tmuxステータスバーにgit表示)
│   │   └── config.yml
│   ├── starship.toml            # Starshipプロンプト (XDGネイティブ)
│   ├── nvim/                    # Neovim設定 (lazy.nvim, catppuccin, LSP)
│   ├── atuin/                   # Atuin設定
│   ├── rex/                     # Rex設定 (init.lua: キーバインド・カスタムアクション)
│   ├── windows-terminal/        # Windows Terminal設定 (WSLでsettings.jsonにマージ)
│   ├── gwq/                     # gwq設定 (worktree管理)
│   └── claude/                  # Claude Code設定
│
├── Brewfile                     # Homebrewパッケージ (カテゴリ別)
├── bootstrap.sh                 # 新Mac用エントリポイント (curl一発でclone + init.sh)
├── init.sh                      # セットアップオーケストレータ (--dry-run対応)
├── .gitconfig.personal.example  # 個人用Gitテンプレート
├── .gitconfig.work.example      # 仕事用Gitテンプレート
├── CLAUDE.md
├── README.md
├── .gitignore
│
└── scripts/
    ├── lib/
    │   ├── core.sh              # コアユーティリティ (ログ、DRY_RUN対応)
    │   └── platform.sh          # プラットフォーム検出
    ├── setup/
    │   ├── symlinks.sh          # シンボリックリンク (明示的リスト + XDG + 旧リンク清掃)
    │   ├── homebrew.sh          # Homebrewインストール
    │   ├── shell.sh             # シェル環境セットアップ
    │   ├── git.sh               # Git設定（対話的自動生成）
    │   ├── tools.sh             # 追加ツール
    │   └── windows_terminal.sh  # Windows Terminal設定マージ (WSLのみ)
    └── validate.sh              # セットアップ検証 (XDGパス + シェルモジュール + 旧リンク検出)
```
