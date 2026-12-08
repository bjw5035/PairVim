-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- 분할만 딱 두 개 키로 단순하게 (Space w 그룹은 분할/이동/창목록이 섞여있어 헷갈려서 분리)
-- 분할: 현재 파일은 새 창으로 "이동"하고, 원래 창 자리에는 다른 파일(직전에 보던 파일)을 보여 준다
-- (VS Code의 "분할로 이동"과 같다). 보여줄 다른 파일이 없으면(이 창에 파일이 하나뿐이었으면)
-- 복제해서 보여주지 않고, 원래 자리는 빈 화면으로 둔다 — 진짜로 "옮겨진" 것처럼 보이게.
local function split_move(cmd)
  local cur = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local function usable(b)
    return b > 0 and b ~= cur and vim.fn.buflisted(b) == 1
  end
  local other
  local alt = vim.fn.bufnr("#")
  if usable(alt) then
    other = alt
  else
    for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if usable(b.bufnr) then
        other = b.bufnr
        break
      end
    end
  end
  vim.cmd(cmd)
  vim.cmd("wincmd p")
  if other then
    vim.cmd("buffer " .. other)
  else
    vim.cmd("enew")
  end
  require("config.pane-tabs").remove(vim.api.nvim_get_current_win(), cur)
  vim.cmd("wincmd p")
  -- 새 창의 커서는 분할 직전 위치 그대로 둔다(자동 "마지막 위치 복원"이 끼어들어 움직이는 것을 막는다)
  pcall(vim.api.nvim_win_set_cursor, 0, cursor)
end
vim.keymap.set("n", "<leader>[", function() split_move("split") end, { desc = "아래로 분할" })
vim.keymap.set("n", "<leader>]", function() split_move("vsplit") end, { desc = "오른쪽으로 분할" })
vim.keymap.set("n", "<leader>\\", function()
  local pt = require("config.pane-tabs")
  local win = vim.api.nvim_get_current_win()
  -- 탐색기·터미널·떠 있는 창은 "파일 창"으로 세지 않는다. (세면 탐색기가 열린 채로 파일 창이 닫힌다)
  if not pt.is_file_win(win) then
    -- 파일 창이 아닌 곳(탐색기, 터미널 패널)에서 누르면 그 창만 닫는다
    if vim.api.nvim_win_get_config(win).relative == "" then pcall(vim.cmd, "close") end
    return
  end
  local files = pt.file_wins()
  local tabs = pt.list(win)
  if #tabs > 1 then
    -- 탭이 여럿이면 분할 중이든 아니든 항상 지금 탭 하나만 닫는다.
    pt.close()
  elseif #files > 1 then
    -- 이 창의 마지막 탭이고 다른 분할 창도 있다: 창 자체를 닫는다(VS Code가 그룹을 닫는 방식과 같다).
    local b = vim.api.nvim_win_get_buf(win)
    if vim.bo[b].modified then
      local shown_elsewhere = false
      for _, w in ipairs(vim.api.nvim_list_wins()) do
        if w ~= win and vim.api.nvim_win_get_buf(w) == b then
          shown_elsewhere = true
          break
        end
      end
      if not shown_elsewhere then
        local ans = vim.fn.confirm(
          ("저장하지 않은 변경이 있습니다: %s"):format(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t")),
          "&Save 저장\n&Discard 버리고 닫기\n&Cancel 취소",
          3
        )
        if ans == 1 then
          vim.api.nvim_buf_call(b, function() vim.cmd("write") end)
        elseif ans ~= 2 then
          return -- 취소: 아무것도 닫지 않는다
        end
      end
    end
    vim.cmd("close")
    -- 다른 창에 지금 "보이는 중"이 아니어도, 그 창의 탭 목록에 배경 탭으로 남아 있을 수 있다
    -- (pt.is_tracked_anywhere가 그것까지 본다) - 그런데도 그냥 지우면 그 창의 탭이 조용히
    -- 같이 사라진다.
    if not pt.is_tracked_anywhere(b) and vim.api.nvim_buf_is_valid(b) then
      pcall(vim.api.nvim_buf_delete, b, { force = true })
    end
  else
    -- 마지막 파일: nvim 은 종료하지 않고 그 파일만 닫는다(저장 안 한 변경은 pane-tabs 가 물어본다).
    -- 닫은 자리에는 시작 화면을 보여 주고, 탐색기가 열려 있으면 그쪽으로 포커스를 옮긴다.
    local before = vim.api.nvim_win_get_buf(win)
    pt.close(win)
    -- 저장 확인에서 취소했으면(같은 버퍼가 그대로) 아무것도 하지 않는다 - 단, Snacks가 플로팅 창용으로
    -- 만든 이름 없는 스크래치 버퍼(buflisted=false)가 도킹되어 이 자리에 남아 있는 경우는 예외다.
    -- pt.close는 "탭으로 추적된" 버퍼(buflisted)만 다뤄서 이런 버퍼는 조용히 그냥 둔다 - 그래서
    -- 그 경우엔 직접 비워서(:enew) 아래에서 시작 화면을 열 수 있게 한다.
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == before then
      local b = before
      if vim.bo[b].buftype == "" and not vim.bo[b].buflisted and vim.api.nvim_buf_get_name(b) == "" and not vim.bo[b].modified then
        vim.api.nvim_win_call(win, function() vim.cmd("enew") end)
      else
        return
      end
    end
    local ok, snacks = pcall(require, "snacks")
    if ok and snacks.dashboard and vim.api.nvim_win_is_valid(win) and vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "snacks_dashboard" then
      -- win 을 넘겨서 "닫은 그 창 안에" 시작 화면을 그린다. 넘기지 않으면 Snacks 가 화면 전체를 덮는 플로팅 창으로 열어서,
      -- 이후 탐색기(l)로 연 파일이 그 아래 원래 창에 열려 시작 화면에 가려져 "파일이 안 뜬다"로 보였다.
      pcall(snacks.dashboard.open, { win = win })
    end
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "snacks_picker_list" then
        vim.api.nvim_set_current_win(w)
        return
      end
    end
  end
end, { desc = "창 닫기 (탭이 여럿이면 탭만, 마지막 파일이면 그 파일만 닫고 탐색기로)" })

-- 탭(버퍼) 이동/닫기를 Shift+h/l 대신 더 직관적인 Tab 키로 (브라우저 탭 전환과 같은 느낌)
-- 탭은 창마다 따로다: 이동·닫기는 현재 창의 탭 목록 안에서만 한다.
vim.keymap.set("n", "<Tab>", function() require("config.pane-tabs").cycle(1) end, { desc = "다음 탭(이 창)" })
vim.keymap.set("n", "<S-Tab>", function() require("config.pane-tabs").cycle(-1) end, { desc = "이전 탭(이 창)" })
vim.keymap.set("n", "<S-l>", function() require("config.pane-tabs").cycle(1) end, { desc = "다음 탭(이 창)" })
vim.keymap.set("n", "<S-h>", function() require("config.pane-tabs").cycle(-1) end, { desc = "이전 탭(이 창)" })
vim.keymap.set("n", "]b", function() require("config.pane-tabs").cycle(1) end, { desc = "다음 탭(이 창)" })
vim.keymap.set("n", "[b", function() require("config.pane-tabs").cycle(-1) end, { desc = "이전 탭(이 창)" })
vim.keymap.set("n", "<leader>bd", function() require("config.pane-tabs").close() end, { desc = "이 창에서 탭 닫기" })

-- Space h: 실제로 쓰는 단축키만 모아서 Space 메뉴(which-key) 안에서 바로 고르는 모음
-- (별도 팝업 창 없이, Space를 눌렀을 때 보이는 그 목록 안에서 바로 보고 실행)
local function feed(keys)
  return function()
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "m", false)
  end
end

vim.keymap.set("n", "<leader>hf", feed("<leader>ff"), { desc = "파일 찾기" })
vim.keymap.set("n", "<leader>hr", feed("<leader>fr"), { desc = "최근 파일" })
vim.keymap.set("n", "<leader>hg", feed("<leader>/"), { desc = "텍스트 검색" })
vim.keymap.set("n", "<leader>he", feed("<leader>e"), { desc = "파일 탐색기 토글" })
vim.keymap.set("n", "<leader>ht", feed("<Tab>"), { desc = "다음 탭(버퍼)" })
vim.keymap.set("n", "<leader>hb", feed("<leader>bd"), { desc = "탭(버퍼) 닫기" })
vim.keymap.set("n", "<leader>hs", feed("<leader>["), { desc = "아래로 분할" })
vim.keymap.set("n", "<leader>hv", feed("<leader>]"), { desc = "오른쪽으로 분할" })
vim.keymap.set("n", "<leader>hx", feed("<leader>\\"), { desc = "분할 창 닫기" })
vim.keymap.set("n", "<leader>hc", feed("<leader>ca"), { desc = "코드 액션" })
vim.keymap.set("n", "<leader>ha", feed("<F2>"), { desc = "AI 패널 선택 (Claude/Codex)" })
-- gd/gr/K는 Space가 아니라 g 접두사(LazyVim 기본 LSP 키맵)라 Space 메뉴에서 못 찾기 쉬움 - 여기 같이 등록
vim.keymap.set("n", "<leader>hd", feed("gd"), { desc = "변수/함수 정의로 이동 (gd)" })
vim.keymap.set("n", "<leader>hu", feed("gr"), { desc = "이 변수/함수 쓰인 곳 전체 (gr, 참조)" })
vim.keymap.set("n", "<leader>hk", feed("K"), { desc = "커서 위 설명 보기 (hover)" })
-- gd/gr로 점프한 뒤 원래 보던 곳으로: Neovim 기본 점프 목록 이동(<C-o>/<C-i>)
vim.keymap.set("n", "<leader>ho", feed("<C-o>"), { desc = "이동하기 전 위치로 돌아가기 (<C-o>)" })
vim.keymap.set("n", "<leader>hi", feed("<C-i>"), { desc = "되돌아간 뒤 다시 앞으로 (<C-i>)" })

local ok_wk_h, wk_h = pcall(require, "which-key")
if ok_wk_h then
  wk_h.add({ { "<leader>h", group = "단축키 모음", icon = { icon = "★", color = "yellow" } } })
end

-- 터미널(셸) 패널: 편집하던 화면 아래에 기존 셸을 그대로 쓴다. 나가지 않고 terraform 등을 돌린다.
--   Space t t  셸 패널 토글(현재 파일이 있는 폴더에서 시작)   Space t r / F5  현재 파이썬 파일 실행   Space t p  terraform plan
--   Space t v  terraform validate   Space t f  terraform fmt   Space t a  terraform apply는 일부러 만들지 않았다
local shell_term
-- 처음 열 때는 toggleterm 전역 size(=AI 패널용 panel_size, 가로폭 기준 함수)가
-- 잘못 적용돼 패널이 화면을 거의 다 차지하던 버그가 있어 16줄로 강제한다.
-- 그 다음부터는 강제하지 않아서, 사용자가 직접 리사이즈(Ctrl-w +/-, 마우스 드래그)한
-- 크기가 persist_size(toggleterm 기본 동작)로 세션 내내 유지된다.
-- 셸이 exit 로 끝나 shell_term 이 다시 만들어지면, 새 터미널은 크기를 기억 못 하므로
-- 이 플래그도 같이 리셋해서 "처음 여는 것"으로 되돌린다 - 안 그러면 다음 F7 이
-- 전역 size 로 떨어져 똑같이 화면을 거의 다 차지하는 버그가 재발한다.
local shell_sized = false
-- 대시보드 도킹 / 포커스 이동(둘 다 "Invalid terminal direction", E21 같은 오류를 막는다)은
-- Space a c/x AI 패널과 공유한다 — lua/config/term-util.lua 참고.
local term_util = require("config.term-util")
local focus_main = term_util.focus_main
local dock_dashboard = term_util.dock_dashboard
local function shell_dir()
  -- 포커스가 지금 파일 창에 있으면 그 파일 기준, AI 패널 등 터미널 안에서 F7 을 눌렀으면
  -- (현재 버퍼가 파일이 아니므로) 마지막으로 보고 있던 실제 파일 기준으로 간다.
  local f = vim.api.nvim_buf_get_name(0)
  if f ~= "" and vim.bo.buftype == "" then
    return vim.fn.fnamemodify(f, ":p:h")
  end
  local last = term_util.last_file()
  if last then return vim.fn.fnamemodify(last, ":p:h") end
  return vim.fn.getcwd()
end
local function get_shell()
  if not shell_term then
    local Terminal = require("toggleterm.terminal").Terminal
    shell_term = Terminal:new({
      direction = "horizontal",
      size = 16,
      close_on_exit = true,
      start_in_insert = true,
      on_exit = function(t)
        -- 셸이 끝나면(exit) 죽은 터미널 창이 남지 않게 정리하고, 다음 F7 가 새 셸을 연다
        shell_term = nil
        shell_sized = false
        vim.schedule(function() pcall(function() t:shutdown() end) end)
      end,
    })
    term_util.register_panel("shell", shell_term)
  end
  return shell_term
end
local function shell_toggle()
  local t = get_shell()
  local opening = not t:is_open()
  -- 포커스를 옮기기(dock_dashboard/focus_main) 전에, 지금 보던 파일 기준으로 먼저 계산해 둔다.
  local dir = opening and shell_dir() or nil
  if opening then term_util.close_other_panels("shell") end
  dock_dashboard()
  focus_main()
  if opening and dir then
    if t.job_id then
      -- 이미 떠 있던 셸: 매번 그 파일 폴더로 이동한다(VS Code가 터미널을 열 때처럼).
      t:send("cd " .. vim.fn.shellescape(dir))
    else
      t.dir = dir
    end
  end
  if shell_sized then
    t:toggle()
  else
    shell_sized = true
    t:toggle(16, "horizontal")
  end
  if opening then term_util.ensure_terminal_insert(t) end
end
local function shell_run(cmd)
  local dir = shell_dir()
  local t = get_shell()
  if not t:is_open() then
    if not t.job_id then t.dir = dir end
    term_util.close_other_panels("shell")
    dock_dashboard()
    focus_main()
    if shell_sized then
      t:open()
    else
      shell_sized = true
      t:open(16, "horizontal")
    end
    term_util.ensure_terminal_insert(t)
  end
  t:send("cd " .. vim.fn.shellescape(dir) .. " && " .. cmd)
end
-- 현재 파일 실행(Space t r 또는 F5): 아래에 실행 전용 패널을 열어 `python3 파일` 을 직접 돌린다.
--  - 저장 안 한 변경은 먼저 저장하고, 파일이 있는 폴더에서 실행한다(그 폴더의 todos.json 같은 상대 경로 파일을 그대로 쓴다).
--  - input() 이 있는 프로그램은 패널에서 바로 입력한다(패널이 열리면 입력 모드로 시작).
--  - 끝나면 출력이 패널에 남는다. 코드를 고치고 다시 F5 를 누르면 이전 실행을 끄고 새로 돌린다.
--  - 패널 안: F8 노멀 모드 → q 로 닫기, 또는 F5 로 코드 창으로 돌아가 다시 실행. (셸 패널 F7 과는 별개다)
local run_term
local function run_file()
  if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
    vim.notify("실행할 파일이 아닙니다(파일 창에서 눌러 주세요).", vim.log.levels.WARN)
    return
  end
  if vim.bo.filetype ~= "python" then
    vim.notify("지금은 파이썬 파일만 실행합니다. (셸 패널은 F7)", vim.log.levels.WARN)
    return
  end
  local py = (vim.fn.executable("python3") == 1 and "python3") or (vim.fn.executable("python") == 1 and "python") or nil
  if not py then
    vim.notify("python3 를 찾지 못했습니다. 설치되어 있는지 확인하세요.", vim.log.levels.ERROR)
    return
  end
  if vim.bo.modified then pcall(vim.cmd, "silent write") end
  local file, dir = vim.fn.expand("%:t"), vim.fn.expand("%:p:h")
  if run_term then
    local old = run_term
    run_term = nil
    pcall(function() old:shutdown() end)
  end
  term_util.close_other_panels("run")
  dock_dashboard()
  focus_main()
  local cmd = py .. " " .. vim.fn.shellescape(file)
  -- tkinter 는 pip 이 아니라 시스템 패키지라, 쓰는 파일인데 없으면 설치한 뒤 실행한다(sudo 비밀번호는 패널에 입력)
  require("config.ko-font")() -- GUI 창의 한글이 깨지지 않게
  local src = "\n" .. table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  if (src:find("\n%s*import%s+tkinter") or src:find("\n%s*from%s+tkinter")) and vim.fn.executable("apt") == 1 then
    vim.fn.system({ py, "-c", "import tkinter" })
    if vim.v.shell_error ~= 0 then cmd = "sudo apt install -y python3-tk && " .. cmd end
  end
  local Terminal = require("toggleterm.terminal").Terminal
  local t
  t = Terminal:new({
    cmd = cmd,
    dir = dir,
    direction = "horizontal",
    close_on_exit = false,
    start_in_insert = true,
    on_open = function(term)
      local back = function()
        pcall(vim.cmd, "stopinsert")
        pcall(vim.cmd, "wincmd p")
        run_file()
      end
      vim.keymap.set({ "n", "t" }, "<F5>", back, { buffer = term.bufnr, desc = "코드 창으로 돌아가 다시 실행" })
      vim.keymap.set("n", "q", function() term:shutdown() end, { buffer = term.bufnr, desc = "실행 패널 닫기" })
    end,
    on_exit = function() if run_term == t then run_term = nil end end,
  })
  run_term = t
  term_util.register_panel("run", t)
  t:open(16) -- 크기는 open 에 넘겨야 적용된다(안 넘기면 세로 패널용 기본값이 쓰여 화면을 덮는다)
  term_util.ensure_terminal_insert(t)
end
vim.keymap.set("n", "<leader>tr", run_file, { desc = "현재 파일 실행 (python3)" })
vim.keymap.set("n", "<F5>", run_file, { desc = "현재 파일 실행 (python3)" })
vim.keymap.set("n", "<leader>tt", shell_toggle, { desc = "셸 패널 토글" })
-- 터미널 모드에서도 똑같이 shell_toggle()을 거친다 - 예전엔 "t" 모드에서 shell_term:toggle()을
-- 직접 불러서, Claude/Codex 패널 "안"(터미널 모드)에서 F7 을 누르면 다른 패널을 먼저 닫는
-- close_other_panels 와 크기 강제 로직을 건너뛰어 레이아웃이 깨졌다(둘 다 열린 채로 남음).
vim.keymap.set({ "n", "i", "t" }, "<F7>", shell_toggle, { desc = "셸 패널 토글" })
vim.keymap.set("n", "<leader>tp", function() shell_run("terraform plan") end, { desc = "terraform plan (이 파일 폴더)" })
vim.keymap.set("n", "<leader>tv", function() shell_run("terraform validate") end, { desc = "terraform validate" })
vim.keymap.set("n", "<leader>tf", function() shell_run("terraform fmt") end, { desc = "terraform fmt" })
local ok_wk_t, wk_t = pcall(require, "which-key")
if ok_wk_t then
  wk_t.add({ { "<leader>t", group = "터미널/terraform", icon = { icon = "★", color = "yellow" } } })
end

-- 브랜치 생성: 종류(feat/chore) + Jira 티켓 번호 + 작업 내용을 물어서
-- "git pull origin main && git checkout -b <종류>/<티켓>/<작업내용>" 을 셸 패널에서 실행한다.
-- (회사에서 매번 손으로 치는 pull → checkout -b 조합, 브랜치 이름 규칙을 그대로 따른다)
local function git_branch_new()
  vim.ui.select({ "feat", "chore" }, { prompt = "브랜치 종류" }, function(kind)
    if not kind then return end
    vim.ui.input({ prompt = "Jira 티켓 번호 (예: GAS-12345)" }, function(ticket)
      if not ticket or ticket == "" then return end
      vim.ui.input({ prompt = "작업 내용 (예: add-chart-for-s3-bucket)" }, function(work)
        if not work or work == "" then return end
        local slug = work:gsub("%s+", "-"):lower()
        local branch = kind .. "/" .. ticket .. "/" .. slug
        shell_run("git pull origin main && git checkout -b " .. vim.fn.shellescape(branch))
      end)
    end)
  end)
end
vim.keymap.set("n", "<leader>gb", git_branch_new, { desc = "브랜치 생성 (pull + checkout -b)" })

