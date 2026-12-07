-- toggleterm 패널(F7 셸, Space a c/x AI)을 열기 전에 공통으로 해야 하는 처리.
-- ai-terminal.lua 와 keymaps.lua(F7 셸 패널)가 같이 쓴다 — 따로 복사해두면
-- 한쪽만 고치고 잊어버리기 쉬워서 여기 하나로 모았다.
local M = {}

-- 파일 없이 켠 시작 화면(Snacks 대시보드)은 화면 전체를 덮는 플로팅 창이다.
-- 그 위에서 패널을 열면 플로팅 창 뒤에 가려지거나, 포커스가 엉뚱한(수정 불가능한)
-- 대시보드 버퍼로 남아 입력이 안 먹힌다(E21). 패널을 열기 전에 대시보드를
-- 플로팅이 아닌 일반 창 안으로 옮겨("도킹") 둔다.
function M.dock_dashboard()
  local float
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative ~= "" and vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "snacks_dashboard" then
      float = w
      break
    end
  end
  if not float then return end
  -- "빈 이름 없는 창"이 (드물게) 여러 개 있을 수 있다 - 그 중 제일 큰 창을 고른다(진짜 메인
  -- 편집 영역일 가능성이 높다). 탐색기/피커 같은 작은 사이드바는 이미 buftype/name 조건으로
  -- 제외된다. 첫 번째로 찾아지는 걸 그냥 쓰면(목록 순서는 임의) 엉뚱한 창에 도킹될 수 있었다.
  local base, base_area = nil, -1
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local b = vim.api.nvim_win_get_buf(w)
    if vim.api.nvim_win_get_config(w).relative == "" and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) == "" then
      local area = vim.api.nvim_win_get_width(w) * vim.api.nvim_win_get_height(w)
      if area > base_area then
        base, base_area = w, area
      end
    end
  end
  local ok, snacks = pcall(require, "snacks")
  if not (base and ok and snacks.dashboard) then return end
  pcall(vim.api.nvim_win_close, float, true)
  if vim.api.nvim_win_is_valid(base) then
    vim.api.nvim_set_current_win(base)
    pcall(snacks.dashboard.open, { win = base })
  end
end

-- 탐색기(Explorer) 같은 플로팅 창, 또는 다른 터미널/피커 창에 포커스가 있으면
-- toggleterm 이 분할 기준 창을 못 찾아 "Invalid terminal direction" 오류를 낸다.
-- 패널을 열기 전에 포커스를 일반 파일창(또는 도킹된 대시보드)으로 옮긴다.
function M.focus_main()
  local cur = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_config(cur).relative == "" and vim.bo[vim.api.nvim_win_get_buf(cur)].buftype ~= "terminal" then
    return
  end
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local b = vim.api.nvim_win_get_buf(w)
    local ft = vim.bo[b].filetype
    if vim.api.nvim_win_get_config(w).relative == "" and vim.bo[b].buftype ~= "terminal" and not ft:find("^snacks_picker") and not ft:find("^snacks_layout") then
      vim.api.nvim_set_current_win(w)
      return
    end
  end
end

-- toggleterm 은 "이미 열려 있는 터미널 창이 있으면" (direction 과 무관하게!) 새 터미널을
-- 그 창 옆에 rightbelow vsplit 으로 붙여버린다(botright split 로 화면 전체 하단에 펴지
-- 않는다). 그래서 AI 패널(세로)이 열려 있는 채로 F7 셸(가로)을 처음 열면 하단 가로 패널이
-- 아니라 AI 패널 옆 좁은 세로 칸으로 열린다. 패널들을 서로 배타적으로 만들어 이걸 피한다:
-- 하나를 열기 전에 다른 패널들을 먼저 닫는다.
local panels = {}

function M.register_panel(name, term)
  panels[name] = term
end

function M.close_other_panels(except)
  for name, term in pairs(panels) do
    if name ~= except and term:is_open() then term:close() end
  end
end

-- 방금까지 보고 있던(=실제 편집 중인) 파일을 기억해 둔다. AI 패널의 "@파일 자동 첨부"와
-- F7 셸의 "그 파일 폴더로 cd" 가 둘 다 필요로 해서 여기 하나로 모았다 — 패널(터미널) 창에
-- 포커스가 있을 때는 vim.api.nvim_buf_get_name(0) 이 그 터미널 이름을 가리켜서 못 쓴다.
local last_file
local function track_file(buf)
  if vim.bo[buf].buftype ~= "" then return end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then return end
  local ft = vim.bo[buf].filetype
  if ft:find("^snacks_") or ft == "help" or ft == "qf" then return end
  last_file = name
end
-- BufEnter만으로 충분하다(창을 옮기면 항상 같이 온다) — BufWinEnter까지 같이 걸면
-- 거의 매번 둘 다 불려서 같은 파일을 두 번 기록하는 중복만 생긴다.
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function(a) track_file(a.buf) end,
})

function M.last_file() return last_file end

-- toggleterm 은 열 때 터미널 모드로 들어가는지(persist_mode/start_in_insert)를 자체적으로
-- 처리하지만, 그 타이밍에 기대지 않고 열고 난 뒤 직접 한 번 더 보장한다 - 패널이 Normal
-- 모드로 열리면 바로 타이핑했을 때 "E21: modifiable is off" 로 보인다(터미널 버퍼는 터미널
-- 모드에서만 입력이 job 으로 가고, Normal 모드에서의 문자 입력은 진짜 버퍼 수정 시도라 막힌다).
function M.ensure_terminal_insert(term)
  vim.schedule(function()
    if not term:is_open() then return end
    if vim.api.nvim_get_current_win() ~= term.window then return end
    local m = vim.fn.mode()
    if m ~= "t" and m ~= "i" then vim.cmd("startinsert") end
  end)
end

return M
