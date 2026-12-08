--   nvim --headless -u NONE -l tests/test_py_imports.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
package.path = root .. "/lua/?.lua;" .. package.path
local py = require("config.py-imports")
local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
vim.fn.writefile({}, dir .. "/mylocal.py")
vim.cmd("edit " .. dir .. "/a.py")
vim.api.nvim_buf_set_lines(0, 0, -1, false, {
  "import os, mylocal", "import pv_missing_one", "from pv_missing_two.sub import x",
  "try:", "    import pv_optional", "except ImportError:", "    pass", "from . import rel",
})
vim.bo.filetype = "python"
py.check(0)
vim.wait(5000, function() return #vim.diagnostic.get(0) >= 2 end)
local lines = vim.tbl_map(function(d) return d.lnum end, vim.diagnostic.get(0))
table.sort(lines)
local ok = vim.deep_equal(lines, { 1, 2 })
print((ok and "PASS  " or "FAIL  ") .. "없는 패키지 줄만 표시: " .. vim.inspect(lines))
vim.fn.delete(dir, "rf")
vim.cmd(ok and "qa!" or "cq!")
