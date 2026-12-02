-- 자주 오가는 레포(인프라/argocd/PairVim 설정/Obsidian)를 등록해두고, 경로를 매번 타이핑하지 않고
-- 키 하나로 그 디렉토리로 cd + 파일 찾기를 바로 연다.
local M = {}

local projects = {
  { name = "PairVim 설정", path = "~/.config/nvim" },
  { name = "GalaxyStore infra", path = "/mnt/c/GalaxyStore/infra" },
  { name = "GalaxyStore argocd", path = "/mnt/c/GalaxyStore/argocd" },
  { name = "ISSEP infra", path = "/mnt/c/GalaxyStore/ISSEP-infra" },
  { name = "Obsidian 노트", path = "/mnt/c/Users/jw123.byun/Documents/Obsidian/obsidianNote" },
}

function M.pick()
  vim.ui.select(projects, {
    prompt = "프로젝트로 이동",
    format_item = function(p) return p.name .. "  (" .. p.path .. ")" end,
  }, function(choice)
    if not choice then return end
    local dir = vim.fn.fnamemodify(choice.path, ":p")
    if vim.fn.isdirectory(dir) == 0 then
      vim.notify("폴더가 없습니다: " .. dir, vim.log.levels.WARN, { title = "PairVim" })
      return
    end
    vim.cmd("cd " .. vim.fn.fnameescape(dir))
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<leader>ff", true, false, true), "m", false)
  end)
end

function M.setup()
  vim.keymap.set("n", "<leader>fp", M.pick, { desc = "프로젝트 전환" })
end

return M
