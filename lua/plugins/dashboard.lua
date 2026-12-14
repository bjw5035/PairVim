-- 시작 화면에서는 Ctrl+F/B/D/U 로 화면이 밀려 로고가 사라지지 않게 막는다.
-- 시작 화면은 VeryLazy 보다 먼저 열리므로 autocmds.lua 가 아니라 여기(스펙을 읽는 시점)에서 등록한다.
-- (snacks.nvim 의 init 에 넣으면 LazyVim 쪽 init 을 덮어쓸 수 있어 피했다.)
-- snacks 는 filetype 을 autocmd 없이 지정해서 FileType 이벤트가 오지 않고, term-util/pane-tabs 처럼 다른 창에
-- 시작 화면을 그리는 경우에는 "현재 버퍼"가 시작 화면이 아니다. 그래서 이벤트마다 시작 화면 버퍼를 전부 찾아서 건다.
local function block_dashboard_keys()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "snacks_dashboard" then
      for _, k in ipairs({ "<C-f>", "<C-b>", "<C-d>", "<C-u>" }) do
        vim.keymap.set({ "n", "x" }, k, "<Nop>", { buffer = buf, silent = true })
      end
    end
  end
end
local dash_keys_group = vim.api.nvim_create_augroup("pairvim_dashboard_keys", { clear = true })
vim.api.nvim_create_autocmd("User", { group = dash_keys_group, pattern = "SnacksDashboardOpened", callback = block_dashboard_keys })
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, { group = dash_keys_group, callback = block_dashboard_keys })

-- 버퍼별 매핑이 어떤 이유로 빠지는 경우를 대비한 전역 안전망: Ctrl+F/B/D/U 를 누를 때 현재 버퍼가
-- 시작 화면이면 아무 일도 하지 않고, 아니면 원래 동작(noice 의 Ctrl+F 스크롤 포함)을 그대로 한다.
-- noice 가 VeryLazy 에서 자기 Ctrl+F/B 를 다시 걸 수 있어서 그보다 늦게 덮는다.
local function install_dashboard_guard()
  for _, key in ipairs({ "<C-f>", "<C-b>", "<C-d>", "<C-u>" }) do
    local prev = vim.fn.maparg(key, "n", false, true)
    if not (prev.desc and prev.desc:find("pairvim guard", 1, true)) then
      vim.keymap.set({ "n", "x", "s" }, key, function()
        if vim.bo.filetype == "snacks_dashboard" then return "" end
        if type(prev.callback) == "function" then return prev.callback() or "" end
        return vim.api.nvim_replace_termcodes(key, true, false, true)
      end, { expr = true, silent = true, desc = "pairvim guard: " .. key })
    end
  end
end
vim.api.nvim_create_autocmd("User", {
  group = dash_keys_group,
  pattern = "VeryLazy",
  callback = function() vim.defer_fn(install_dashboard_guard, 200) end,
})


local KO_DESC = {
  ["Find File"] = "파일 찾기",
  ["New File"] = "새 파일",
  ["Projects"] = "프로젝트",
  ["Find Text"] = "텍스트 찾기",
  ["Recent Files"] = "최근 파일",
  ["Config"] = "설정",
  ["Restore Session"] = "세션 복원",
  ["Lazy Extras"] = "확장 기능",
  ["Lazy"] = "플러그인 관리",
  ["Quit"] = "종료",
}

return {
  {
    "snacks.nvim",
    opts = function(_, opts)
      opts.dashboard = opts.dashboard or {}
      -- 시작 화면의 세로 위치: 처음 그릴 때 창 높이로 가운데를 한 번만 계산해 고정한다(아래 섹션 함수).
      -- Snacks 기본값(row = nil)은 다시 그릴 때마다 가운데를 새로 계산해서, 탐색기(Space e)를 열어 창 크기가 바뀌면
      -- 시작 화면이 아래로 밀려 내려갔다. (가로는 창이 좁아지면 가운데를 다시 잡는 것이 정상이다.)
      local DASH_HEIGHT = 23 -- 시작 화면 전체 줄 수(헤더 6 + 메뉴 11 + 빈 줄/시작 정보). 섹션을 바꾸면 이 값도 맞춘다.
      opts.dashboard.preset = opts.dashboard.preset or {}
      opts.dashboard.preset.header = [[
          ██████╗  █████╗  ██╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗
          ██╔══██╗ ██╔══██╗ ██║ ██╔══██╗ ██║   ██║ ██║ ████╗ ████║
          ██████╔╝ ███████║ ██║ ██████╔╝ ██║   ██║ ██║ ██╔████╔██║
          ██╔═══╝  ██╔══██║ ██║ ██╔══██╗ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║
          ██║      ██║  ██║ ██║ ██║  ██║  ╚████╔╝  ██║ ██║ ╚═╝ ██║
          ╚═╝      ╚═╝  ╚═╝ ╚═╝ ╚═╝  ╚═╝   ╚═══╝   ╚═╝ ╚═╝     ╚═╝
   ]]

      -- 시작 화면 키 목록에 "PairVim 업데이트"(u)를 종료(q) 앞에 끼워 넣는다. 그릴 때마다 목록을 새로 만들어서
      -- 새 커밋 개수가 바뀌면 시작 화면을 닫았다 열지 않고 다시 그리기만 하면 반영된다.
      opts.dashboard.sections = {
        { section = "header" },
        {
          gap = 0, -- 메뉴 항목 사이 빈 줄 없음(시작 화면 높이를 줄여 낮은 터미널에서도 잘리지 않게)
          padding = 1,
          function(self)
            -- 높이(height)가 실제로 바뀔 때만 다시 계산한다. 탐색기/AI 패널은 세로 분할(폭만 바뀜)이라
            -- 안 걸리고, F7 셸 패널(가로 분할)처럼 진짜 높이가 바뀌는 경우에는 다시 가운데를 잡는다.
            -- (높이가 그대로인데 매번 다시 계산하면 탐색기 토글만으로도 미세하게 흔들린다 - 그래서 캐싱한다)
            if self._pairvim_height ~= self._size.height then
              self._pairvim_height = self._size.height
              self._pairvim_row = math.max(math.floor((self._size.height - DASH_HEIGHT) / 2), 0)
            end
            self.opts.row = self._pairvim_row
            local keys = vim.deepcopy(self.opts.preset.keys or {})
            local item = require("config.pair").dash_item()
            local pos = #keys + 1
            for i, k in ipairs(keys) do
              if k.key == "q" then
                pos = i
                break
              end
            end
            table.insert(keys, pos, item)
            -- "git 히스토리 정리" 바로가기(<leader>ah 와 같은 동작). ai-terminal.lua 플러그인이
            -- 아직 로드되기 전이면(이론상으로만, lazy=false 라 보통은 이미 끝나 있다) 조용히 건너뛴다.
            table.insert(keys, pos, {
              key = "h",
              desc = "git 히스토리 정리 요청 (AI)",
              action = function()
                local fn = require("config.ai_actions").summarize_git_history
                if fn then
                  fn()
                else
                  vim.notify("AI 패널이 아직 준비되지 않았습니다.", vim.log.levels.WARN, { title = "PairVim" })
                end
              end,
            })
            for _, k in ipairs(keys) do
              k.icon = nil -- 아이콘 폭 오계산으로 좁은 폭에서 한글이 깨지는 걸 막기 위해 아이콘 없이 표시
            end
            return keys
          end,
        },
        { section = "startup" },
      }

      for _, item in ipairs(opts.dashboard.preset.keys or {}) do
        if KO_DESC[item.desc] then
          item.desc = KO_DESC[item.desc]
        end
      end
    end,
  },
}
