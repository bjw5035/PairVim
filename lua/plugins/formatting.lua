-- 저장할 때 terraform/yaml 파일을 자동으로 정리한다(들여쓰기/스타일을 손으로 안 맞춰도 됨).
-- opts만 선언해서 LazyVim 기본 conform.nvim 설정에 포맷터를 더한다(lsp-yaml.lua/lsp-terraform.lua와 같은 방식).
-- 실행 바이너리(terraform, yamlfmt)는 mason으로 자동 설치한다.
local mason_util = require("config.mason-util")

vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    mason_util.ensure_pkg("terraform")
    mason_util.ensure_pkg("yamlfmt")
  end,
})

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        terraform = { "terraform_fmt" },
        tf = { "terraform_fmt" },
        ["terraform-vars"] = { "terraform_fmt" },
        yaml = { "yamlfmt" },
      },
    },
  },
}
