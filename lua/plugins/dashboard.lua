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
      -- 큰 글자 로고는 66칸 가까이 필요해서, 창을 나눠 좁아진 패널(탐색기 옆, AI 패널 옆 등)에서는
      -- 오른쪽이 잘렸다. 폭이 모자라면 한 줄짜리 작은 로고로 대신 보여준다.
      local BIG_HEADER = [[
          ██████╗  █████╗  ██╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗
          ██╔══██╗ ██╔══██╗ ██║ ██╔══██╗ ██║   ██║ ██║ ████╗ ████║
          ██████╔╝ ███████║ ██║ ██████╔╝ ██║   ██║ ██║ ██╔████╔██║
          ██╔═══╝  ██╔══██║ ██║ ██╔══██╗ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║
          ██║      ██║  ██║ ██║ ██║  ██║  ╚████╔╝  ██║ ██║ ╚═╝ ██║
          ╚═╝      ╚═╝  ╚═╝ ╚═╝ ╚═╝  ╚═╝   ╚═══╝   ╚═╝ ╚═╝     ╚═╝
   ]]
      -- 큰 로고와 같은 계열(박스드로잉) 폰트(figlet calvin_s)를 작게 쓴 버전. 큰 로고가
      -- 그냥 통짜 텍스트로 축소되면 메뉴 글자 크기와 안 어울려 보여서, 비슷한 스타일을 유지한다.
      local SMALL_HEADER = [[
╔═╗┌─┐┬┬─┐╦  ╦┬┌┬┐
╠═╝├─┤│├┬┘╚╗╔╝││││
╩  ┴ ┴┴┴└─ ╚╝ ┴┴ ┴
]]
      local BIG_HEADER_WIDTH = 70
      opts.dashboard.preset.header = BIG_HEADER

      -- 시작 화면 키 목록에 "PairVim 업데이트"(u)를 종료(q) 앞에 끼워 넣는다. 그릴 때마다 목록을 새로 만들어서
      -- 새 커밋 개수가 바뀌면 시작 화면을 닫았다 열지 않고 다시 그리기만 하면 반영된다.
      opts.dashboard.sections = {
        function(self)
          -- 메뉴 줄(키 목록)은 opts.width(기본 60칸) 기준으로 폭을 계산해서, 창이 그보다 좁으면
          -- 전체 줄이 왼쪽으로 화면 밖까지 밀려 나가 설명 글자(특히 한글 첫 글자)가 잘렸다.
          -- 실제 창 폭을 넘지 않게 맞춰 준다(다른 섹션들도 같은 self.opts 를 보므로 여기서 한 번만).
          self.opts.width = math.min(60, self._size.width)
          local wide = self._size.width >= BIG_HEADER_WIDTH
          return { header = wide and BIG_HEADER or SMALL_HEADER, padding = wide and 2 or 1 }
        end,
        {
          gap = 0, -- 메뉴 항목 사이 빈 줄 없음(시작 화면 높이를 줄여 낮은 터미널에서도 잘리지 않게)
          padding = 1,
          function(self)
            -- 높이(height)가 실제로 바뀔 때만 다시 계산한다. 탐색기/AI 패널은 세로 분할(폭만 바뀜)이라
            -- 안 걸리고, F7 셸 패널(가로 분할)처럼 진짜 높이가 바뀌는 경우에는 다시 가운데를 잡는다.
            -- (높이가 그대로인데 매번 다시 계산하면 탐색기 토글만으로도 미세하게 흔들린다 - 그래서 캐싱한다)
            -- 작은 로고는 4줄 더 짧으니(헤더 7줄+padding 2줄 vs 3줄+padding 1줄 차이), 폭에 따라
            -- 전체 높이 기준(DASH_HEIGHT)도 같이 보정한다.
            local wide = self._size.width >= BIG_HEADER_WIDTH
            local dash_height = wide and DASH_HEIGHT or (DASH_HEIGHT - 4)
            if self._pairvim_height ~= self._size.height or self._pairvim_wide ~= wide then
              self._pairvim_height = self._size.height
              self._pairvim_wide = wide
              self._pairvim_row = math.max(math.floor((self._size.height - dash_height) / 2), 0)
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
