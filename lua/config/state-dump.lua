-- :PairState - 창이 안 닫히는 등의 문제를 알려 줄 때 쓰는 상태 기록(~/pv-state.txt). 파일 내용은 담지 않는다.
vim.api.nvim_create_user_command("PairState", function()
  local rev = vim.trim(vim.fn.system({ "git", "-C", vim.fn.stdpath("config"), "log", "--oneline", "-1" }))
  local out = { rev, "err=" .. vim.v.errmsg, "F6=" .. vim.fn.maparg("<F6>", "n"), "leader\\=" .. vim.fn.maparg("<leader>\\", "n") }
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local b = vim.api.nvim_win_get_buf(w)
    out[#out + 1] = ("%s%d rel=%s ft=%s bt=%s listed=%s mod=%s name=%s"):format(
      w == vim.api.nvim_get_current_win() and "*" or " ", w, vim.api.nvim_win_get_config(w).relative,
      vim.bo[b].filetype, vim.bo[b].buftype, tostring(vim.bo[b].buflisted), tostring(vim.bo[b].modified),
      vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t"):sub(1, 40))
  end
  vim.fn.writefile(out, vim.fn.expand("~/pv-state.txt"))
  vim.notify("저장했습니다: ~/pv-state.txt")
end, { desc = "창 상태 기록" })
