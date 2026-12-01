-- Terraform(.tf) 파일에서도 gd(정의로 이동)·gr(참조)·K(문서) 가 실제 LSP로 동작하도록
-- terraform-ls 를 붙인다. 이게 없으면 gd 가 vim 기본 동작(단순 텍스트 검색)으로 떨어져서
-- VS Code의 Ctrl+클릭과 달리 전혀 엉뚱한 곳으로 이동한다.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- nvim-lspconfig 번들 설정의 on_attach 가 vim.lsp.codelens.enable() 을 부르는데,
        -- 이 API 는 이 Neovim(0.11.6)에는 없어서 매번 "ON_ATTACH_ERROR" 가 떴다.
        -- codelens 는 LazyVim 기본값(opts.codelens.enabled = false)과도 맞지 않으니 꺼 둔다.
        terraformls = {
          on_attach = function() end,
        },
      },
    },
  },
}
