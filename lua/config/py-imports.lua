-- 설치되지 않은 파이썬 패키지를 import 줄에 에러로 표시한다.
-- 언어 서버(pyright)는 내장 타입 정보 때문에 tkinter 처럼 실제로 없는 모듈도 있다고 보므로,
-- F5 가 쓰는 파이썬에게 직접 물어본다. 파일은 실행하지 않고 문법만 읽는다.
local M = {}
local ns = vim.api.nvim_create_namespace("pairvim_py_imports")

local script = [[
import ast, sys, importlib.util
try:
    tree = ast.parse(sys.stdin.buffer.read())
except (SyntaxError, ValueError):
    sys.exit(0)
sys.path.append(sys.argv[1])
# try 안의 import 는 없어도 되는 선택 의존성이라 건너뛴다
skip = {id(n) for t in ast.walk(tree) if isinstance(t, ast.Try) for s in t.body for n in ast.walk(s)}
for n in ast.walk(tree):
    if id(n) in skip:
        continue
    if isinstance(n, ast.Import):
        names = [a.name for a in n.names]
    elif isinstance(n, ast.ImportFrom) and not n.level:
        names = [n.module]
    else:
        continue
    for name in names:
        top = name.split(".")[0]
        if importlib.util.find_spec(top) is None:
            print(n.lineno, top)
]]

function M.check(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].filetype ~= "python" or vim.bo[buf].buftype ~= "" then return end
  if vim.fn.executable("python3") ~= 1 then return end
  local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":p:h")
  local src = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
  -- -I: 파일 폴더의 ast.py 같은 것이 검사 스크립트에 끼어들지 않게
  vim.system({ "python3", "-I", "-c", script, dir }, { stdin = src, text = true }, vim.schedule_wrap(function(r)
    if r.code ~= 0 or not vim.api.nvim_buf_is_valid(buf) then return end
    local diags = {}
    for line, name in r.stdout:gmatch("(%d+) ([^\r\n]+)") do
      table.insert(diags, {
        lnum = tonumber(line) - 1,
        col = 0,
        severity = vim.diagnostic.severity.ERROR,
        source = "PairVim",
        message = ("패키지 '%s' 가 설치되어 있지 않습니다"):format(name),
      })
    end
    vim.diagnostic.set(ns, buf, diags)
  end))
end

vim.api.nvim_create_autocmd({ "FileType", "BufEnter", "BufWritePost", "InsertLeave", "TextChanged" }, {
  group = vim.api.nvim_create_augroup("pairvim_py_imports", { clear = true }),
  callback = function(a) M.check(a.buf) end,
})
for _, b in ipairs(vim.api.nvim_list_bufs()) do M.check(b) end

M.ns = ns
return M
