-- Rex (https://www.superlogical.com/rex/docs) 設定
--
-- Ghostty + tmux 構成のキー操作を Rex ネイティブの機能で再現する:
--   tmux session → Rex session / tmux window → Rex tab / tmux pane → Rex pane
--
-- 反映: rex config reload   (ファイルの監視はしないので変更後に必ず実行)
-- 検証: rex config check && rex keymap
--
-- テーマ・フォント・透過などの見た目は init.lua では設定できない
-- (Rex の Settings で設定する。README の「Rex」節を参照)。

local HOME = os.getenv("HOME") or ""

-- アクション内の rex.exec はRexサーバーの環境で動くため、Homebrewのパスを補う
local PATH = table.concat({
    "/opt/homebrew/bin",
    "/usr/local/bin",
    "/home/linuxbrew/.linuxbrew/bin",
    "/usr/bin",
    "/bin",
    os.getenv("PATH") or "",
}, ":")

-- ===========================================
-- ヘルパー
-- ===========================================

-- コマンドを実行して stdout を行のリストで返す。失敗時は nil とエラー文
local function exec_lines(argv, opts)
    opts = opts or {}
    opts.env = { PATH = PATH }
    opts.timeout = opts.timeout or 10
    local r, err = rex.exec(argv, opts)
    if not r then return nil, err end
    if not r.ok then
        local msg = (r.stderr ~= "" and r.stderr) or ("exit " .. tostring(r.code))
        return nil, argv[1] .. ": " .. msg:gsub("%s+$", "")
    end
    local lines = {}
    for line in r.stdout:gmatch("[^\n]+") do
        lines[#lines + 1] = line
    end
    return lines
end

local function expand_home(p)
    if p:sub(1, 1) == "~" then return HOME .. p:sub(2) end
    return p
end

-- label が一致するセッションを開く。無ければ cwd で新規作成する
-- (tmux の new-session -A -s <name> -c <dir> + switch-client 相当)
local function open_session(label, cwd)
    local list, err = rex.call("session.list")
    if not list then return nil, err end
    local session_id
    for _, s in ipairs(list.sessions or {}) do
        if s.label == label then
            session_id = s.session_id
            break
        end
    end
    if not session_id then
        local created, cerr = rex.call("session.create", {
            label = label,
            initial_windows = {
                {
                    layout = rex.layout.block{
                        flavor = "com.superlogical.terminal.shell",
                        options = { cwd = cwd },
                    },
                },
            },
        })
        if not created then return nil, cerr end
        session_id = created.session_id
    end
    rex.client.queue("session.select", { session_id = session_id })
    return { session_id = session_id, label = label }
end

-- ===========================================
-- カスタムアクション (コマンドパレットにも表示される)
-- ===========================================

-- ghq のリポジトリを選んで、そのリポジトリのセッションを開く
-- (旧 tmux prefix+g / ghq-tmux 相当。セッション名も ghq-tmux と同じ owner-repo)
rex.action{
    name = "ghq_open",
    title = "Open ghq Repository…",
    category = "dotfiles",
    keywords = "ghq repository project session",
    run = function(ctx, args)
        local root_lines, err = exec_lines({ "ghq", "root" })
        if not root_lines then return nil, err end
        local root = root_lines[1]
        local repos, lerr = exec_lines({ "ghq", "list" })
        if not repos then return nil, lerr end

        local items = {}
        for _, repo in ipairs(repos) do
            -- gwq の worktree (owner/repo@branch) は gwq_open 側で扱う
            if not repo:find("@", 1, true) then
                items[#items + 1] = { id = repo, title = repo, icon = "folder" }
            end
        end
        local repo = rex.ui.pick{ title = "Repository", items = items }
        if not repo then return nil end

        local owner, name = repo:match("([^/]+)/([^/]+)$")
        local label = ((owner or "") .. "-" .. (name or repo)):gsub("%.", "-")
        return open_session(label, root .. "/" .. repo)
    end,
}

-- gwq session name: owner と feature-/fix- 等のブランチ接頭辞を除く
-- (.config/shell/gwq-tmux.sh の gwq-session-name と同じ規則)
local function gwq_session_name(dir)
    local base = dir:match("([^/]+)$") or dir
    local repo, branch = base:match("^([^@]*)@(.*)$")
    if not repo then
        return (base:gsub("[%./@]", "-"))
    end
    for _, p in ipairs({ "feature-", "fix-", "bugfix-", "hotfix-" }) do
        if branch:sub(1, #p) == p then
            branch = branch:sub(#p + 1)
            break
        end
    end
    return ((repo .. "-" .. branch):gsub("[%./]", "-"))
end

-- gwq の worktree を選んで、その worktree のセッションを開く
-- (旧 tmux prefix+w / gwq-tmux 相当)
rex.action{
    name = "gwq_open",
    title = "Open gwq Worktree…",
    category = "dotfiles",
    keywords = "gwq worktree branch session",
    run = function(ctx, args)
        local cfg, err = exec_lines({ "gwq", "config", "get", "worktree.basedir" })
        if not cfg or not cfg[1] then
            return nil, err or "gwq: worktree.basedir is not configured"
        end
        local basedir = expand_home(cfg[1])
        local dirs, ferr = exec_lines({
            "/usr/bin/find", basedir, "-maxdepth", "4", "-type", "d", "-name", "*@*",
        })
        if not dirs then return nil, ferr end
        table.sort(dirs)

        local items = {}
        for _, d in ipairs(dirs) do
            local rel = d:sub(#basedir + 2)
            items[#items + 1] = { id = d, title = rel, icon = "folder" }
        end
        if #items == 0 then return nil, "gwq: no worktrees under " .. basedir end
        local dir = rex.ui.pick{ title = "Worktree", items = items }
        if not dir then return nil end
        return open_session(gwq_session_name(dir), dir)
    end,
}

-- pane をリサイズしてから resize モードに入る (tmux の bind -r H/J/K/L 相当)
rex.action{
    name = "resize_repeat",
    title = "Resize Pane and Enter Resize Mode",
    category = "dotfiles",
    args = { direction = "string" },
    run = function(ctx, args)
        rex.client.queue("pane.resize", { direction = args.direction })
        rex.client.queue("client.mode.enter", { name = "resize" })
    end,
}

-- ===========================================
-- Cmd キー (旧 Ghostty の keybind。tmux prefix 送信の代わりにRexの機能を直接呼ぶ)
-- ===========================================

-- Cmd+N → 新規タブ (旧: tmux new-window)。新規セッションはパレット / Cmd+T>g から
rex.bind("cmd+n", "client.tab.new")
-- Cmd+W → pane を閉じる (Rex既定の client.close と同じなので書かない)
-- Cmd+1-9 → タブ切替 (Rex既定の client.tab.goto と同じなので書かない)

-- Cmd+H/J/K/L → pane 移動
rex.bind("cmd+h", "pane.focus", { direction = "left" })
rex.bind("cmd+j", "pane.focus", { direction = "down" })
rex.bind("cmd+k", "pane.focus", { direction = "up" })
rex.bind("cmd+l", "pane.focus", { direction = "right" })
-- Cmd+K の既定 (セッション切替) は Cmd+T>s / Cmd+T>t に移す

-- Cmd+\ / Cmd+| / Cmd+¥ → 縦分割 (左右に並べる)
rex.bind("cmd+\\", "pane.split", { direction = "right" })
rex.bind("cmd+shift+\\", "pane.split", { direction = "right" })
rex.bind("cmd+[IntlYen]", "pane.split", { direction = "right" })
rex.bind("cmd+shift+[IntlYen]", "pane.split", { direction = "right" })
-- Cmd+- → 横分割 (上下に並べる)。既定の文字サイズ縮小は Cmd+T>- ではなくパレットから
rex.bind("cmd+-", "pane.split", { direction = "down" })

-- ===========================================
-- prefix シーケンス (旧 tmux prefix = Ctrl+T。Ghostty では Cmd+T でも送っていた)
-- ===========================================

local PREFIXES = { "cmd+t", "ctrl+t" }

local function bind_prefixed(key, action, args)
    for _, p in ipairs(PREFIXES) do
        rex.bind(p .. ">" .. key, action, args)
    end
end

-- Ctrl+T を2回で端末に Ctrl+T を送る (fzf のファイル検索など)
rex.bind("ctrl+t>ctrl+t", "pane.send_key", { key = "ctrl+t" })

bind_prefixed("c", "client.tab.new")
bind_prefixed("x", "pane.close")
bind_prefixed("z", "pane.zoom")
bind_prefixed("n", "client.tab.next")
bind_prefixed("p", "client.tab.previous")
bind_prefixed("shift+\\", "pane.split", { direction = "right" })
bind_prefixed("-", "pane.split", { direction = "down" })
bind_prefixed("[", "pane.copy_mode.enter")

for i = 1, 9 do
    bind_prefixed(tostring(i), "client.tab.goto", { index = i })
end

-- vim風 pane 移動
bind_prefixed("h", "pane.focus", { direction = "left" })
bind_prefixed("j", "pane.focus", { direction = "down" })
bind_prefixed("k", "pane.focus", { direction = "up" })
bind_prefixed("l", "pane.focus", { direction = "right" })

-- vim風 pane リサイズ。押した後は resize モードで H/J/K/L を続けて押せる
bind_prefixed("shift+h", "resize_repeat", { direction = "left" })
bind_prefixed("shift+j", "resize_repeat", { direction = "down" })
bind_prefixed("shift+k", "resize_repeat", { direction = "up" })
bind_prefixed("shift+l", "resize_repeat", { direction = "right" })

rex.mode("resize", { exclusive = true })
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("resize/" .. key, "pane.resize", { direction = dir })
    rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/enter", "client.mode.exit")

-- ghq / gwq / セッション切替 (旧 tmux の display-popup)
bind_prefixed("g", "ghq_open")
bind_prefixed("w", "gwq_open")
bind_prefixed("s", "session.switch")
bind_prefixed("t", "session.switch")

-- Claude Code の状態 (旧 claude-status サイドバー)。Rex はプログラムの状態を
-- Activity に集約するので、それを開く
bind_prefixed("a", "client.sidebar.activity.toggle")
