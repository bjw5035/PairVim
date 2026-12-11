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
    -- <leader>ff(Find Files Root Dir)는 "현재 버전 파일 기준으로 .git을 찾아 올라가는" 방식이라,
    -- 방금 cd 하기 "전"에 보고 있던 파일(다른 레포일 수 있음)의 git 루트가 그대로 잡혀서 엉뚱한
    -- 저장소를 검색하는 문제가 있었다. root 감지를 건너뛰고 방금 cd 한 cwd를 그대로 쓰게 한다.
    LazyVim.pick("files", { root = false })()
  end)
end

-- 등록하지 않은 폴더로도 바로 옮긴다. 경로를 입력하면 Tab 으로 폴더 이름이 완성되고, ".." 로 위로 간다.
-- cd 만 하고 AI 패널은 건드리지 않으므로, 켜 둔 AI 대화는 그대로 이어진다.
function M.goto_dir()
  local here = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
  vim.ui.input({ prompt = "이동할 폴더: ", default = here:gsub("/?$", "/"), completion = "dir" }, function(input)
    if not input or vim.trim(input) == "" then return end
    local dir = vim.fn.fnamemodify(vim.fn.expand(vim.trim(input)), ":p")
    if vim.fn.isdirectory(dir) == 0 then
      vim.notify("폴더가 없습니다: " .. dir, vim.log.levels.WARN, { title = "PairVim" })
      return
    end
    vim.cmd("cd " .. vim.fn.fnameescape(dir))
    vim.notify("작업 폴더: " .. vim.fn.fnamemodify(vim.fn.getcwd(), ":~"), vim.log.levels.INFO, { title = "PairVim" })
  end)
end

function M.setup()
  -- <leader>fp는 이미 LazyVim/snacks 기본 "Projects" 피커가 쓰고 있어서, 겹치지 않게 fP(대문자)로 둔다.
  vim.keymap.set("n", "<leader>fP", M.pick, { desc = "프로젝트 전환 (직접 등록한 목록)" })
  vim.keymap.set("n", "<leader>fd", M.goto_dir, { desc = "폴더 이동 (경로 입력)" })
end

return M
