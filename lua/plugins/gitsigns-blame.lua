-- VS Code GitLens처럼, 커서가 있는 줄의 git blame(누가/언제/커밋)을 매번 <leader>ghb
-- 누르지 않아도 줄 끝에 항상 흐리게 보여준다.
return {
  "lewis6991/gitsigns.nvim",
  opts = {
    current_line_blame = true,
    current_line_blame_opts = {
      delay = 300,
      virt_text_pos = "eol",
    },
    current_line_blame_formatter = "   <author>, <author_time:%Y-%m-%d> · <summary>",
  },
}
