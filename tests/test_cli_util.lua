--   nvim --headless -u NONE -l tests/test_cli_util.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
package.path = root .. "/lua/?.lua;" .. package.path
local cli = require("config.cli-util")
local fails = 0
local function check(name, cond)
  if not cond then fails = fails + 1 end
  print((cond and "PASS  " or "FAIL  ") .. name)
end

local dir = vim.uv.fs_realpath(vim.fn.fnamemodify(vim.fn.tempname(), ":h"))
local pre = dir .. "/pre"
local pkg = pre .. "/lib/node_modules/x/bin"
vim.fn.mkdir(pkg, "p")
vim.fn.mkdir(pre .. "/bin", "p")
vim.fn.writefile({ "#!/bin/sh" }, pkg .. "/pvcli")
vim.fn.setfperm(pkg .. "/pvcli", "rwxr-xr-x")
vim.uv.fs_symlink(pkg .. "/pvcli", pre .. "/bin/pvcli")
vim.env.PATH = pre .. "/bin:" .. vim.env.PATH

local p, need = cli.locate("pvcli", "/fb")
check("쓸 수 있는 npm 설치: 그 위치", p == pre and not need)
vim.fn.setfperm(pre .. "/lib/node_modules", "r-xr-xr-x")
p, need = cli.locate("pvcli", "/fb")
check("권한 없는 설치: fallback 에 설치", p == "/fb" and need)
vim.fn.setfperm(pre .. "/lib/node_modules", "rwxr-xr-x")
p, need = cli.locate("pv-no-such-cli", "/fb")
check("없음: fallback 에 설치", p == "/fb" and need)
p, need = cli.locate("sh", "/fb")
check("npm 설치 아님: 건드리지 않음", p == nil and not need)

vim.fn.delete(pre, "rf")
vim.cmd(fails == 0 and "qa!" or "cq!")
