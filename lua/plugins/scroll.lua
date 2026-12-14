-- 부드러운 스크롤은 유지하되 짧고 가볍게 (Ctrl+F 버벅임 줄이기)
return {
  {
    "folke/snacks.nvim",
    opts = {
      scroll = {
        animate = { duration = { step = 15, total = 120 }, easing = "linear" },
      },
    },
  },
}
