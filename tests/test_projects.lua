-- 프로젝트 목록(lua/config/projects.lua) 단위 시험. 플러그인 없이 돈다:
--   nvim --headless -u NONE -l tests/test_projects.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
package.path = root .. "/lua/?.lua;" .. package.path
local fails, total = 0, 0
local function t(name, fn)
  total = total + 1
  local ok, err = pcall(fn)
  if ok then print("PASS  " .. name) else fails = fails + 1; print("FAIL  " .. name .. ": " .. tostring(err)) end
end
local function fresh()
  package.loaded["config.projects"] = nil
  package.loaded["config.projects_local"] = nil
  return require("config.projects")
end

t("개인 파일이 없으면 PairVim 설정 한 줄만 나온다", function()
  package.preload["config.projects_local"] = nil
  local P = fresh()
  local l = P.list()
  assert(#l == 1 and l[1].name == "PairVim 설정", vim.inspect(l))
end)

t("개인 파일의 항목이 뒤에 붙는다", function()
  package.preload["config.projects_local"] = function() return { { name = "내 레포", path = "~/x" } } end
  local P = fresh()
  local l = P.list()
  assert(#l == 2 and l[2].name == "내 레포" and l[2].path == "~/x", vim.inspect(l))
end)

t("형식이 틀린 항목은 건너뛴다", function()
  package.preload["config.projects_local"] = function() return { { name = "ok", path = "~/ok" }, { name = 1, path = "~/bad" }, "문자열", { name = "경로없음" } } end
  local l = fresh().list()
  assert(#l == 2 and l[2].name == "ok", vim.inspect(l))
end)

t("개인 파일이 오류를 내도 기본 목록은 쓴다", function()
  package.preload["config.projects_local"] = function() error("고장") end
  local l = fresh().list()
  assert(#l == 1 and l[1].name == "PairVim 설정", vim.inspect(l))
end)

t("저장소 기본 목록에 개인 폴더·계정 경로가 없다", function()
  package.preload["config.projects_local"] = nil
  local f = io.open(root .. "/lua/config/projects.lua"); local src = f:read("*a"); f:close()
  assert(not src:find("/mnt/c", 1, true), "/mnt/c 경로가 코드에 있다")
  assert(not src:find("/mnt/", 1, true) and not src:find("Users/", 1, true), "개인 계정·마운트 경로가 코드에 있다")
end)

print(("TOTAL %d, FAIL %d"):format(total, fails))
vim.cmd(fails == 0 and "qa!" or "cq!")
