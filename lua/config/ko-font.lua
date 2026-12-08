-- WSL 의 리눅스에는 한글 글꼴이 없어 tkinter 같은 GUI 창의 한글이 깨진다.
-- 한글 글꼴이 하나도 없으면 Windows 글꼴 폴더를 사용자 fontconfig 에 연결한다(sudo 불필요).
return function(win_fonts)
  win_fonts = win_fonts or "/mnt/c/Windows/Fonts"
  if vim.fn.executable("fc-list") ~= 1 or vim.fn.filereadable(win_fonts .. "/malgun.ttf") ~= 1 then return end
  if vim.trim(vim.fn.system({ "fc-list", ":lang=ko" })) ~= "" then return end
  local config = vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")
  local dir = config .. "/fontconfig/conf.d"
  vim.fn.mkdir(dir, "p")
  vim.fn.writefile({
    '<?xml version="1.0"?>',
    '<!DOCTYPE fontconfig SYSTEM "fonts.dtd">',
    "<fontconfig>",
    "  <dir>" .. win_fonts .. "</dir>",
    "</fontconfig>",
  }, dir .. "/99-pairvim-windows-fonts.conf")
  vim.notify("한글 글꼴이 없어 Windows 글꼴을 연결했습니다.", vim.log.levels.INFO)
end
