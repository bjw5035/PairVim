-- conform.nvim 포맷터·nvim-lint 린터처럼 mason-lspconfig가 자동 설치해주지 않는(LSP 서버가 아닌)
-- mason 패키지를 기동 시 자동 설치한다. formatting.lua/lint-terraform.lua가 같이 쓴다.
local M = {}

function M.ensure_pkg(name)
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

return M
