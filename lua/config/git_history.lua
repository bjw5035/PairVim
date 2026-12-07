-- "git 히스토리 보고 정리해줘" 요청(<leader>ah / 시작 화면 h)을 보낼 때, 저장소별로 마지막에
-- 어디(커밋)까지 정리를 요청했는지 기억해 둔다. 안 그러면 매번 AI 세션이 새로 시작될 때마다
-- 전체 히스토리를 처음부터 다시 정리하게 된다 - PairVim 자신과 회사의 여러 프로젝트를 같은
-- nvim 세션에서 오가며 쓰므로 저장소(git root) 경로별로 따로 기억한다.
local M = {}

local state_file = vim.fn.stdpath("data") .. "/pairvim_git_history.json"

local function load()
  local f = io.open(state_file, "r")
  if not f then return {} end
  local content = f:read("*a")
  f:close()
  local ok, data = pcall(vim.json.decode, content)
  return (ok and type(data) == "table") and data or {}
end

local function save(data)
  local f = io.open(state_file, "w")
  if not f then return end
  f:write(vim.json.encode(data))
  f:close()
end

local function git_root(cwd)
  local out = vim.fn.system({ "git", "-C", cwd, "rev-parse", "--show-toplevel" })
  if vim.v.shell_error ~= 0 then return nil end
  return vim.trim(out)
end

local function head(root)
  local out = vim.fn.system({ "git", "-C", root, "rev-parse", "HEAD" })
  if vim.v.shell_error ~= 0 then return nil end
  return vim.trim(out)
end

-- PairVim은 파일을 열어도 cwd가 자동으로 따라가지 않는다(프로젝트 전환, <leader>fP 를 안 쓰고
-- 다른 레포 파일을 그냥 열어서 보면 cwd는 예전 그대로다). 그래서 날것의 getcwd() 대신, F7
-- 셸(shell_dir(), keymaps.lua)과 같은 방식으로 "지금 실제로 보고 있는 파일" 기준으로 찾는다.
local function current_dir()
  local name = vim.api.nvim_buf_get_name(0)
  if name ~= "" and vim.bo.buftype == "" then
    return vim.fn.fnamemodify(name, ":p:h")
  end
  local ok, term_util = pcall(require, "config.term-util")
  if ok then
    local last = term_util.last_file()
    if last then return vim.fn.fnamemodify(last, ":p:h") end
  end
  return vim.fn.getcwd()
end

-- 현재 보고 있는 파일 기준 git 저장소로 이번에 보낼 프롬프트를 만든다. request_body 는 "뭘 정리해
-- 달라고 할지"(항목 목록) - 범위(scope) 문구만 여기서 붙인다, 항목 목록은 호출하는 쪽(ai-terminal.lua)
-- 한 곳에만 둬서 두 군데(최초/범위 지정) 프롬프트가 따로 놀지 않게 한다.
-- 반환: prompt(보낼 문구, 새 커밋이 없으면 nil), skip_reason(보낼 게 없을 때 보여줄 메시지)
function M.build_prompt(request_body)
  local root = git_root(current_dir())
  local scope
  if root then
    local h = head(root)
    if h then
      local data = load()
      local last = data[root]
      if last == h then
        return nil, ("마지막 정리(커밋 %s) 이후 새 커밋이 없습니다."):format(last:sub(1, 7))
      end
      data[root] = h
      save(data)
      scope = last and ("커밋 %s 이후 git 히스토리(git log %s..HEAD)"):format(last:sub(1, 7), last) or nil
    end
  end
  scope = scope or "최근 git 히스토리" -- git 저장소가 아니거나 이 저장소가 처음이면 범위 없이
  return scope .. "를 보고 아래 항목을 정리해줘:\n" .. request_body
end

return M
