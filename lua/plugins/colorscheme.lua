-- 컬러스킴: catppuccin mocha. 윈도우 터미널(terminal-setup.sh 의 Catppuccin Mocha, 배경 #282828)과 배경을 맞추려고
-- base 만 #282828 로 바꾼다(mantle·crust 는 같은 계열의 더 어두운 중립 회색). catppuccin 은 LazyVim 에 이미 들어 있다.
-- 되돌리기: color_overrides 를 지우거나 colorscheme 을 "tokyonight" 로. 포인트 색은 config/autocmds.lua 가 현재 스킴에서 읽어 온다.
-- term_colors: nvim의 :terminal(ANSI 0~15색)을 catppuccin 팔레트로 맞춘다. 기본은 꺼져 있어서,
-- Claude Code/Codex/lazygit/F7 셸이 전부 nvim 기본 터미널 색(스킴과 안 맞음)으로 보였다.
return {
  { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin-mocha" } },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      term_colors = true,
      color_overrides = {
        mocha = { base = "#282828", mantle = "#222222", crust = "#1b1b1b" },
      },
    },
  },
}
