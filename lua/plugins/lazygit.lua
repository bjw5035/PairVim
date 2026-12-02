-- git status/diff/add/commit/push 를 한 화면(TUI)에서 처리한다. snacks.nvim(이미 LazyVim 핵심
-- 의존성)에 내장된 lazygit 통합을 쓴다 - 컬러스킴에 맞춰 테마까지 자동으로 맞춰준다.
-- 외부 lazygit 바이너리가 필요하다: 처음 써보기 전에 `sudo apt install lazygit` 로 설치해야 한다.
return {
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>gg", function() Snacks.lazygit.open() end, desc = "lazygit 열기" },
    },
  },
}
