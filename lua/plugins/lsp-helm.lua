-- Helm 차트 템플릿(filetype="helm", config/autocmds.lua에서 templates/*.yaml·*.tpl을 이렇게 바꿔 둠)에
-- Go 템플릿 문법을 이해하는 전용 LSP(helm_ls)를 붙인다. yaml-language-server는 filetype="yaml"에만
-- 붙어서 helm 파일은 건드리지 않는다 - 그래서 {{ ... }} 를 YAML로 파싱하려다 나던 가짜 에러가 없어진다.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        helm_ls = {},
      },
    },
  },
}
