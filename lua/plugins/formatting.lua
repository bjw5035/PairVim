-- 저장할 때 terraform/yaml 파일을 자동으로 정리한다(들여쓰기/스타일을 손으로 안 맞춰도 됨).
-- opts만 선언해서 LazyVim 기본 conform.nvim 설정에 포맷터를 더한다(lsp-yaml.lua/lsp-terraform.lua와 같은 방식).
-- 실행 바이너리(terraform, yamlfmt)는 mason으로 자동 설치한다.
local function ensure_mason_pkg(name)
  local ok, registry = pcall(require, "mason-registry")
  if not ok then return end
  local function install()
    local pkg_ok, pkg = pcall(registry.get_package, name)
    if not pkg_ok or pkg:is_installed() then return end
    vim.notify(name .. " 설치 중 (mason)...", vim.log.levels.INFO)
    pkg:install():once("closed", function()
      vim.schedule(function()
        if pkg:is_installed() then
          vim.notify(name .. " 설치 완료", vim.log.levels.INFO)
        else
          vim.notify(name .. " 설치 실패 - :Mason 에서 수동 설치 필요", vim.log.levels.WARN)
        end
      end)
    end)
  end
  if registry.refresh then registry.refresh(install) else install() end
end

vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    ensure_mason_pkg("terraform")
    ensure_mason_pkg("yamlfmt")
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
