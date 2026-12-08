-- 창(분할)마다 자기 탭 목록을 갖는 탭줄. VS Code의 에디터 그룹과 같은 방식이다.
--  - 각 파일 창 위쪽(winbar)에 그 창에서 연 파일들만 탭으로 보인다.
--  - 새로 분할한 창은 현재 파일 하나로 시작한다(VS Code 와 같다). split_move 가 옮긴 파일은 원래 창 목록에서 빠진다.
--  - 탭을 마우스로 누르면 이동, ✕를 누르면 그 창에서만 닫는다.
local M = {}

local function is_file_win(w)
  if not vim.api.nvim_win_is_valid(w) then return false end
  if vim.api.nvim_win_get_config(w).relative ~= "" then return false end
  local b = vim.api.nvim_win_get_buf(w)
  return vim.bo[b].buftype == "" and vim.bo[b].filetype ~= "snacks_dashboard"
end

local function is_tab_buf(b)
  return vim.api.nvim_buf_is_valid(b) and vim.bo[b].buftype == "" and vim.fn.buflisted(b) == 1
end

local function get(w)
  local ok, t = pcall(vim.api.nvim_win_get_var, w, "pv_tabs")
  return ok and t or {}
end

local function set(w, list)
  vim.api.nvim_win_set_var(w, "pv_tabs", list)
end

-- 유효하지 않은 버퍼를 걸러낸 목록
local function clean(w)
  local out = {}
  for _, b in ipairs(get(w)) do
    if is_tab_buf(b) then table.insert(out, b) end
  end
  return out
end

function M.add(w, b)
  if not is_tab_buf(b) then return end
  local list = clean(w)
  if not vim.tbl_contains(list, b) then table.insert(list, b) end
  set(w, list)
end

function M.remove(w, b)
  local out = {}
  for _, x in ipairs(clean(w)) do
    if x ~= b then table.insert(out, x) end
  end
  set(w, out)
end

-- 현재 탭 페이지의 "파일 창" 목록(탐색기·터미널·떠 있는 창 제외)
function M.file_wins()
  local out = {}
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_file_win(w) then table.insert(out, w) end
  end
  return out
end

function M.is_file_win(w) return is_file_win(w) end

function M.list(w) return clean(w or vim.api.nvim_get_current_win()) end

-- 현재 창의 탭을 n칸 이동(순환)
function M.cycle(n)
  local w = vim.api.nvim_get_current_win()
  if not is_file_win(w) then return end
  local list = clean(w)
  if #list < 2 then return end
  local cur = vim.api.nvim_win_get_buf(w)
  local idx = 1
  for i, b in ipairs(list) do if b == cur then idx = i end end
  vim.api.nvim_win_set_buf(w, list[((idx - 1 + n) % #list) + 1])
end

local function in_other_windows(b, except)
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    if w ~= except and vim.tbl_contains(clean(w), b) then return true end
  end
  return false
end

-- 어떤 창에서든(지금 보여지는 중이든, 다른 창의 탭 목록에 배경 탭으로만 남아있든) 이 버퍼가
-- 아직 추적되고 있는지. keymaps.lua의 <leader>\(창 자체를 닫는 경로)가 "다른 창에 떠 있는지"를
-- 현재 보이는 버퍼만으로 판단하면, 다른 창에 배경 탭으로만 남아 있던 같은 파일도 같이
-- 버퍼삭제돼 버렸다 - 그 창의 탭 목록까지 같이 확인해서 그런 경우를 막는다.
function M.is_tracked_anywhere(b)
  return in_other_windows(b, -1)
end

-- 이 창에서 파일 탭 하나를 닫는다. 다른 창에도 없으면 버퍼 자체를 닫는다.
function M.close(w, b)
  w = w or vim.api.nvim_get_current_win()
  b = b or vim.api.nvim_win_get_buf(w)
  if not vim.api.nvim_win_is_valid(w) or not is_tab_buf(b) then return end
  if vim.bo[b].modified and not in_other_windows(b, w) then
    local ans = vim.fn.confirm(("저장하지 않은 변경이 있습니다: %s"):format(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t")), "&Save 저장\n&Discard 버리고 닫기\n&Cancel 취소", 3)
    if ans == 1 then
      vim.api.nvim_buf_call(b, function() vim.cmd("write") end)
    elseif ans ~= 2 then
      return
    end
  end
  local list = clean(w)
  local idx = 1
  for i, x in ipairs(list) do if x == b then idx = i end end
  M.remove(w, b)
  local rest = clean(w)
  if vim.api.nvim_win_get_buf(w) == b then
    if #rest > 0 then
      vim.api.nvim_win_set_buf(w, rest[math.min(idx, #rest)])
    else
      -- 이 창의 마지막 탭: 창이 여럿이면 창을 닫고, 하나뿐이면 빈 버퍼로 둔다
      local n = 0
      for _, x in ipairs(vim.api.nvim_tabpage_list_wins(0)) do if is_file_win(x) then n = n + 1 end end
      -- 옆에 시작 화면 창이 있어도 이 창은 닫는다(시작 화면은 파일 창으로 세지 않는다)
      local has_dashboard = false
      for _, x in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if x ~= w and vim.api.nvim_win_get_config(x).relative == "" and vim.bo[vim.api.nvim_win_get_buf(x)].filetype == "snacks_dashboard" then
          has_dashboard = true
        end
      end
      if n > 1 or has_dashboard then
        pcall(vim.api.nvim_win_close, w, true)
      elseif vim.api.nvim_buf_get_name(b) == "" then
        -- 이름 없는 버퍼에서 :enew 는 같은 버퍼를 재사용해 탭이 다시 생긴다 - 대신 시작 화면을 연다
        local ok, snacks = pcall(require, "snacks")
        if ok and snacks.dashboard then pcall(snacks.dashboard.open, { win = w }) end
      else
        vim.api.nvim_win_call(w, function() vim.cmd("enew") end)
      end
    end
  end
  if not in_other_windows(b, -1) and vim.api.nvim_buf_is_valid(b) and vim.fn.bufwinid(b) == -1 then
    pcall(vim.api.nvim_buf_delete, b, { force = true })
  end
end

-- 마우스 처리
function _G.PairTabGo(bufnr)
  local pos = vim.fn.getmousepos()
  if pos.winid > 0 and vim.api.nvim_win_is_valid(pos.winid) and is_tab_buf(bufnr) then
    vim.api.nvim_set_current_win(pos.winid)
    vim.api.nvim_win_set_buf(pos.winid, bufnr)
  end
end
function _G.PairTabClose(bufnr)
  local pos = vim.fn.getmousepos()
  if pos.winid > 0 then M.close(pos.winid, bufnr) end
end

local function esc(s) return (s:gsub("%%", "%%%%")) end

-- winbar 문자열: 창 번호를 인자로 받아(창마다 winbar 값에 번호를 박아 둔다) 그 창의 탭 목록을 만든다.
-- 탭이 창 너비보다 많으면 활성 탭 주변만 보여 주고 양쪽에 숨은 개수(‹3 / 5›)를 표시한다.
function _G.PairTabs(w)
  if not w or not vim.api.nvim_win_is_valid(w) then return "" end
  local cur = vim.api.nvim_win_get_buf(w)
  local okm, mini = pcall(require, "mini.icons")
  local segs, active_idx = {}, 1
  for _, b in ipairs(clean(w)) do
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t")
    if name == "" then name = "[이름 없음]" end
    local active = b == cur
    local icon = ""
    if okm then
      local ic = mini.get("file", name)
      if ic then icon = ic .. " " end
    end
    local modified = vim.bo[b].modified
    local hl = active and "%#TabLineSel#" or "%#TabLine#"
    local bar = active and "%#PairTabAccent#▎" or "%#TabLine# "
    local mod = modified and "%#PairTabModified# ●" or ""
    local str = ("%s%%%d@v:lua.PairTabGo@%s%s%s%s %%X%%#PairTabClose#%%%d@v:lua.PairTabClose@✕%%X%s "):format(
      bar, b, hl, esc(icon .. name), mod, active and "%#TabLineSel#" or "", b, "%#TabLine#")
    -- 화면에서 차지하는 너비(서식 코드는 제외)
    local width = 1 + vim.fn.strdisplaywidth(icon .. name) + (modified and 2 or 0) + 1 + 1 + 1
    if active then active_idx = #segs + 1 end
    table.insert(segs, { str = str, width = width })
  end
  local n = #segs
  if n == 0 then return "" end -- 이 창에 탭이 없으면(스크래치·빈 버퍼 등) 그릴 것이 없다
  local avail = math.max(10, vim.api.nvim_win_get_width(w) - 10) -- 양쪽 "‹12" "12›" 자리를 남긴다
  local lo, hi, used = active_idx, active_idx, (segs[active_idx] and segs[active_idx].width or 0)
  local grew = true
  while grew do
    grew = false
    if hi < n and used + segs[hi + 1].width <= avail then hi = hi + 1; used = used + segs[hi].width; grew = true end
    if lo > 1 and used + segs[lo - 1].width <= avail then lo = lo - 1; used = used + segs[lo].width; grew = true end
  end
  local parts = {}
  if lo > 1 then table.insert(parts, ("%%#PairTabClose# ‹%d "):format(lo - 1)) end
  for i = lo, hi do table.insert(parts, segs[i].str) end
  if hi < n then table.insert(parts, ("%%#PairTabClose# %d› "):format(n - hi)) end
  return table.concat(parts) .. "%#TabLineFill#"
end

local function refresh()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_file_win(w) then
      vim.g.pairvim_had_file = true -- 파일 창이 한 번이라도 있었음(마지막 파일 창이 닫혔을 때 종료하는 동작의 조건)
      M.add(w, vim.api.nvim_win_get_buf(w))
      vim.wo[w].winbar = ("%%{%%v:lua.PairTabs(%d)%%}"):format(w)
    elseif vim.api.nvim_win_get_config(w).relative == "" and vim.wo[w].winbar:find("PairTabs", 1, true) then
      vim.wo[w].winbar = ""
    end
  end
  vim.cmd("redrawstatus")
end

vim.api.nvim_create_autocmd({ "WinNew", "WinClosed", "WinEnter", "BufWinEnter", "BufEnter", "BufWritePost", "BufDelete", "BufModifiedSet" }, {
  group = vim.api.nvim_create_augroup("pairvim_pane_tabs", { clear = true }),
  callback = function() vim.schedule(refresh) end,
})
vim.schedule(refresh)

return M
