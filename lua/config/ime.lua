-- WSL에서는 윈도우 쪽 IME(한/영) 상태를 nvim이 직접 못 바꾸기 때문에, 작은 윈도우용 도구(im-select.exe)를
-- 통해서 영문으로 강제 전환한다. nvim 시작할 때와 입력 모드에서 빠져나올 때(Insert -> Normal) 항상 영문으로.
-- (설치: terminal-setup.sh 가 %LOCALAPPDATA%\im-select\im-select.exe 에 받아 둔다)
local EN_US = "1033"

local function windows_localappdata()
  if vim.fn.has("wsl") ~= 1 then
    return nil
  end
  local out = vim.fn.system({ "cmd.exe", "/c", "echo %LOCALAPPDATA%" })
  out = out:gsub("[\r\n]+$", "")
  if out == "" then
    return nil
  end
  local ok, wsl_path = pcall(function()
    return vim.fn.system({ "wslpath", out }):gsub("[\r\n]+$", "")
  end)
  if not ok or wsl_path == "" then
    return nil
  end
  return wsl_path
end

local im_select_path -- nil = 아직 안 찾아봄, false = 없음, string = 경로
local function get_im_select()
  if im_select_path ~= nil then
    return im_select_path or nil
  end
  local appdata = windows_localappdata()
  local candidate = appdata and (appdata .. "/im-select/im-select.exe")
  if candidate and vim.fn.filereadable(candidate) == 1 then
    im_select_path = candidate
  else
    im_select_path = false
  end
  return im_select_path or nil
end

local function force_english()
  local path = get_im_select()
  if not path then
    return
  end
  vim.fn.jobstart({ path, EN_US }, { detach = true })
end

local group = vim.api.nvim_create_augroup("pairvim_ime_english", { clear = true })

vim.api.nvim_create_autocmd({ "VimEnter", "InsertLeave" }, {
  group = group,
  callback = force_english,
})

-- AI 패널(Claude/Codex 터미널)에서 한글로 채팅하다가 <C-h/j/k/l>로 다른 창으로 바로 넘어가면,
-- Terminal 모드("t")에서 Normal 모드("i")를 거치지 않고 창만 바뀌므로 InsertLeave가 안 터져서
-- 한/영 전환이 안 됐다. 터미널 창을 "나갈 때"(이동 방법과 무관하게) 항상 영문으로 되돌린다.
vim.api.nvim_create_autocmd("WinLeave", {
  group = group,
  pattern = "term://*",
  callback = force_english,
})

-- <C-c>로 Insert 모드를 빠져나오면 InsertLeave가 안 터진다(Neovim 자체 동작, :help i_CTRL-C).
-- <Esc>로 바꿔서 보내면 평소와 똑같이 InsertLeave를 거치게 된다. Insert 모드("i")에만 걸어서
-- 터미널 모드("t") - SSH 등 원격 세션에 보내는 실제 Ctrl-C 신호 - 에는 전혀 영향 없다.
vim.keymap.set("i", "<C-c>", "<Esc>", { desc = "Insert 모드 나가기 (InsertLeave 발생, IME 전환용)" })
