-- terraform_fmt는 스타일(들여쓰기 등)만 맞추고 실제 문제(미사용 변수, deprecated 문법 등)는 못 잡는다.
-- tflint를 붙여서 저장할 때 그런 것까지 진단(vim.diagnostic)으로 띄운다 - trouble 목록과 AI 패널
-- 자동 첨부(@file 뒤 에러/경고 요약) 양쪽에 새 키맵 없이 그대로 얹힌다.
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function() require("config.mason-util").ensure_pkg("tflint") end,
})

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        terraform = { "tflint" },
        tf = { "tflint" },
      },
    },
  },
}
