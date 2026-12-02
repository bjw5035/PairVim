-- 되돌리기(u)를 여러 번 누르지 않고, 편집 히스토리를 트리로 보면서 원하는 시점으로 바로 점프한다.
return {
  {
    "mbbill/undotree",
    cmd = "UndotreeToggle",
    keys = {
      { "<leader>U", "<cmd>UndotreeToggle<cr>", desc = "되돌리기 히스토리 (Undotree)" },
    },
    config = function()
      vim.g.undotree_SetFocusWhenToggle = 1
    end,
  },
}
