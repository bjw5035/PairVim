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

-- 현재 디렉토리의 git 저장소 기준으로 이번에 보낼 프롬프트를 만든다.
-- 반환: prompt(보낼 문구, 새 커밋이 없으면 nil), skip_reason(보낼 게 없을 때 보여줄 메시지)
function M.build_prompt(base_prompt)
  local root = git_root(vim.fn.getcwd())
  if not root then
    return base_prompt, nil -- git 저장소가 아니면(예: 홈 폴더) 범위 없이 그냥 보낸다
  end
  local h = head(root)
  if not h then
    return base_prompt, nil
  end
  local data = load()
  local last = data[root]
  if last == h then
    return nil, ("마지막 정리(커밋 %s) 이후 새 커밋이 없습니다."):format(last:sub(1, 7))
  end
  data[root] = h
  save(data)
  if last then
    return ("커밋 %s 이후 git 히스토리(git log %s..HEAD)만 보고 기술적인 변경 사항과 작업 내용을 정리해줘")
      :format(last:sub(1, 7), last)
  end
  return base_prompt -- 이 저장소는 처음이라 범위 없이 전체 기준으로
end

return M
