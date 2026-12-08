-- npm 으로 설치하는 AI CLI(codex/claude)가 어디에 깔려 있는지 찾는다.
-- `codex update` 는 npm 기본 위치(/usr/local 이면 root 소유)에 설치하려다 EACCES 로 실패하므로,
-- 패널에는 "지금 실행되는 CLI 가 있는 위치"를 npm_config_prefix 로 알려 준다.
local M = {}

-- 반환: prefix, need_install
--   없음 / 권한 없는 곳에만 있음 -> fallback 에 설치해야 한다
--   npm 설치가 아님(공식 설치 스크립트 등) -> nil, false (건드리지 않는다)
function M.locate(bin, fallback)
  local path = vim.fn.exepath(bin)
  if path == "" then return fallback, true end
  local real = vim.uv.fs_realpath(path) or path
  local prefix = real:match("^(.*)/lib/node_modules/")
  if not prefix then return nil, false end
  if vim.fn.filewritable(prefix .. "/lib/node_modules") == 2 then return prefix, false end
  return fallback, true
end

return M
