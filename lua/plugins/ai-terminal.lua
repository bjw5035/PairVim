local function panel_size()
  return math.floor(vim.o.columns * 0.35)
end

return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {
      size = panel_size,
      direction = "vertical",
      persist_size = true,
      close_on_exit = false,
      start_in_insert = true,
      shade_terminals = false,
    },
    config = function(_, opts)
      require("toggleterm").setup(opts)

      -- npm 전역 설치 경로가 PATH에 없는 새 환경에서도 codex/claude를 바로 찾도록 보정
      local npm_prefix = vim.fn.expand("~/.npm-global")
      local npm_bin = npm_prefix .. "/bin"
      if not string.find(vim.env.PATH or "", npm_bin, 1, true) then
        vim.env.PATH = npm_bin .. ":" .. (vim.env.PATH or "")
      end
      -- agy(Antigravity CLI)는 npm이 아니라 공식 설치 스크립트가 ~/.local/bin 에 받아 둔다
      local local_bin = vim.fn.expand("~/.local/bin")
      if not string.find(vim.env.PATH or "", local_bin, 1, true) then
        vim.env.PATH = local_bin .. ":" .. (vim.env.PATH or "")
      end

      -- 새 머신에서 이 설정을 받아 nvim을 처음 켰을 때, CLI가 없으면 자동으로 설치
      local function ensure_cli(bin, install_cmd, force)
        if not force and vim.fn.executable(bin) == 1 then
          return
        end
        -- npm 설치일 때만 npm 유무를 확인한다 (agy는 curl|bash 스크립트라 npm이 필요 없다)
        if install_cmd[1] == "npm" and vim.fn.executable("npm") ~= 1 then
          vim.notify(bin .. " CLI 자동 설치를 건너뜁니다: npm이 없습니다(node/npm 설치 후 다시 열어주세요)", vim.log.levels.WARN)
          return
        end
        vim.notify(bin .. " CLI 설치 중... (" .. table.concat(install_cmd, " ") .. ")", vim.log.levels.INFO)
        vim.fn.jobstart(install_cmd, {
          on_exit = function(_, code)
            vim.schedule(function()
              if code == 0 then
                vim.notify(bin .. " CLI 설치 완료", vim.log.levels.INFO)
              else
                vim.notify(
                  bin .. " CLI 자동 설치 실패 (code " .. code .. ") - 수동 설치 필요: " .. table.concat(install_cmd, " "),
                  vim.log.levels.WARN
                )
              end
            end)
          end,
        })
      end

      -- 전역 npm 설정(npm config)은 바꾸지 않는다. CLI 위치를 찾아서 없거나 권한 없는 곳에만 있으면
      -- ~/.npm-global 에 설치하고, 패널 안의 업데이트(codex update 등)도 같은 위치를 쓰게 한다.
      local cli_env = {}
      for bin, pkg in pairs({ codex = "@openai/codex", claude = "@anthropic-ai/claude-code" }) do
        local prefix, need_install = require("config.cli-util").locate(bin, npm_prefix)
        if need_install then
          -- 권한 없는 사본보다 새로 설치하는 쪽이 먼저 잡히도록 PATH 맨 앞에 둔다
          vim.env.PATH = npm_bin .. ":" .. vim.env.PATH
          ensure_cli(bin, { "npm", "install", "-g", "--prefix", npm_prefix, pkg }, true)
        end
        cli_env[bin] = prefix and { npm_config_prefix = prefix } or nil
      end
      -- Gemini CLI는 2026-06-18부터 개인/AI Pro·Ultra 계정 로그인을 막아서(구글 공식 발표),
      -- 구글이 유도하는 후속 제품인 Antigravity CLI(agy)로 바꿨다. npm 패키지가 없고 공식 설치
      -- 스크립트(curl | bash)로만 설치된다.
      ensure_cli("agy", { "bash", "-c", "curl -fsSL https://antigravity.google/cli/install.sh | bash" })

      local Terminal = require("toggleterm.terminal").Terminal

      -- 이전 히스토리가 있으면 이어서, 없으면(첫 실행) 코드베이스 분석/가이드를 자동 요청
      -- (git 저장소가 아닌 곳, 예를 들어 홈 폴더에서는 분석 요청을 보내지 않고 그냥 연다)
      local analyze_prompt = "이 디렉토리의 코드베이스를 분석해서 핵심 구조와 시작 가이드를 요약해줘"
      local function fresh_cmd(bin)
        return "{ git rev-parse --is-inside-work-tree >/dev/null 2>&1 && " .. bin .. " '" .. analyze_prompt .. "'; } || " .. bin
      end

      -- Claude/Codex 둘 다 자기 터미널 안에 직접 글자를 그려서, "내 질문/AI 답변" 줄 색은 그
      -- 프로그램 자신이 정한다(nvim 쪽에서 메시지별로 바꿀 수 있는 지점이 없다 - Codex 쪽은 직접
      -- 물어봐서 "코드 블럭/변경 색만 /theme로 바꿀 수 있고, 메시지별 배경색은 소스를 고쳐 빌드해야
      -- 한다"고 확인함). 대신 nvim이 확실히 해 줄 수 있는 건 "지금 Claude 패널인지 Codex 패널인지"
      -- 한눈에 구분되게 하는 것 - 패널 맨 위에 색 있는 이름표(winbar)를 붙인다.
      local function set_panel_bar_hls()
        vim.api.nvim_set_hl(0, "PairVimClaudeBar", { fg = "#1a1a1a", bg = "#D97757", bold = true })
        vim.api.nvim_set_hl(0, "PairVimCodexBar", { fg = "#1a1a1a", bg = "#10A37F", bold = true })
        vim.api.nvim_set_hl(0, "PairVimAgyBar", { fg = "#1a1a1a", bg = "#4285F4", bold = true })
        vim.api.nvim_set_hl(0, "PairVimOllamaBar", { fg = "#1a1a1a", bg = "#E5E5E5", bold = true })
      end
      set_panel_bar_hls()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("pairvim_ai_panel_bars", { clear = true }),
        callback = set_panel_bar_hls,
      })

      local claude = Terminal:new({
        cmd = "claude --continue || " .. fresh_cmd("claude"),
        env = cli_env.claude,
        direction = "vertical",
        size = panel_size,
        close_on_exit = false,
        start_in_insert = true,
        on_open = function(term)
          vim.wo[term.window].winbar = "%#PairVimClaudeBar#  󰚩 Claude Code  %*"
        end,
      })

      local codex = Terminal:new({
        cmd = "codex resume --last || " .. fresh_cmd("codex"),
        env = cli_env.codex,
        direction = "vertical",
        size = panel_size,
        close_on_exit = false,
        start_in_insert = true,
        on_open = function(term)
          vim.wo[term.window].winbar = "%#PairVimCodexBar#  󰛩 Codex  %*"
        end,
      })

      local agy = Terminal:new({
        cmd = "agy -c || " .. fresh_cmd("agy"),
        direction = "vertical",
        size = panel_size,
        close_on_exit = false,
        start_in_insert = true,
        on_open = function(term)
          vim.wo[term.window].winbar = "%#PairVimAgyBar#  ✦ Antigravity  %*"
        end,
      })

      -- Ollama(로컬 모델): 패널을 열면 바로 qwen3:8b 로 대화한다(셸 alias llm 과 같다).
      -- 그 모델이 없는 PC 에서만 설치된 모델을 번호로 고른다. "@파일" 첨부는 지원하지 않아 붙이지 않는다.
      local ollama_script = [=[
command -v ollama >/dev/null || { echo "ollama 가 설치되어 있지 않습니다: https://ollama.com/download"; exit 1; }
list=$(ollama list) || exit 1
models=$(echo "$list" | awk "NR>1{print \$1}")
[ -n "$models" ] || { echo "받은 모델이 없습니다. 예: ollama pull qwen3:8b"; exit 1; }
echo "$models" | grep -qx "qwen3:8b" && exec ollama run qwen3:8b
PS3="모델 번호: "
select m in $models; do [ -n "$m" ] && exec ollama run "$m"; done
]=]
      local ollama = Terminal:new({
        cmd = "bash -c " .. vim.fn.shellescape(ollama_script),
        direction = "vertical",
        size = panel_size,
        close_on_exit = false,
        start_in_insert = true,
        on_open = function(term)
          vim.wo[term.window].winbar = "%#PairVimOllamaBar#  Ollama  %*"
        end,
      })

      -- 대시보드 도킹 / 포커스 이동은 F7 셸 패널과 공유하는 lua/config/term-util.lua 로 옮겼다(중복 방지).
      -- close_other_panels: toggleterm 은 이미 열린 터미널 창이 있으면(방향 무관) 새 터미널을
      -- botright split 이 아니라 그 창 옆에 붙여버리므로, F7 셸이 열려 있으면 그 위에 Claude/Codex가
      -- 좁은 칸으로 끼어 들어온다 - 열기 전에 서로(F7 포함) 먼저 닫아 둔다.
      local term_util = require("config.term-util")
      local dock_dashboard = term_util.dock_dashboard
      local focus_main = term_util.focus_main
      term_util.register_panel("claude", claude)
      term_util.register_panel("codex", codex)
      term_util.register_panel("agy", agy)
      term_util.register_panel("ollama", ollama)

      -- close_other_panels는 "열 때"만 부른다(F7 셸의 shell_toggle과 같은 패턴) - 닫을 때도 부르면
      -- 지금 닫으려는 패널 자신 말고는 어차피 열려 있을 게 없는데도 매번 의미 없이 다른 패널들을
      -- 훑는다.
      local function toggle_claude()
        local opening = not claude:is_open()
        if opening then term_util.close_other_panels("claude") end
        dock_dashboard()
        focus_main()
        claude:toggle()
        if opening then term_util.ensure_terminal_insert(claude) end
      end

      local function toggle_codex()
        local opening = not codex:is_open()
        if opening then term_util.close_other_panels("codex") end
        dock_dashboard()
        focus_main()
        codex:toggle()
        if opening then term_util.ensure_terminal_insert(codex) end
      end

      local function toggle_agy()
        local opening = not agy:is_open()
        if opening then term_util.close_other_panels("agy") end
        dock_dashboard()
        focus_main()
        agy:toggle()
        if opening then term_util.ensure_terminal_insert(agy) end
      end

      local function toggle_ollama()
        local opening = not ollama:is_open()
        if opening then term_util.close_other_panels("ollama") end
        dock_dashboard()
        focus_main()
        ollama:toggle()
        if opening then term_util.ensure_terminal_insert(ollama) end
      end

      local function pick_ai()
        vim.ui.select({ "Claude Code", "Codex", "Antigravity", "Ollama" }, { prompt = "AI 도구 선택" }, function(choice)
          if choice == "Claude Code" then
            toggle_claude()
          elseif choice == "Codex" then
            toggle_codex()
          elseif choice == "Antigravity" then
            toggle_agy()
          elseif choice == "Ollama" then
            toggle_ollama()
          end
        end)
      end

      local ok_wk, wk = pcall(require, "which-key")
      if ok_wk then
        wk.add({ { "<leader>a", group = "AI 도구", icon = { icon = "★", color = "yellow" } } })
      end

      -- 터미널 모드에서는 <leader>(스페이스)를 매핑하지 않는다: 스페이스를 칠 때마다 다음 키를 기다려
      -- 입력이 지연되고, " ac" 같은 글자를 치면 패널이 토글된다. 터미널 안에서는 F2만 쓴다.
      vim.keymap.set({ "n", "i", "t" }, "<F2>", pick_ai, { desc = "AI 도구 선택 (Claude/Codex/Antigravity/Ollama)" })
      -- AI 패널 안(터미널 입력 모드)에서도 한 번에 닫는다. 열려 있는 쪽만 닫고, 다시 열 때는 F2 또는 Space a c/x/g.
      local function close_ai()
        -- 닫을 AI 패널이 없으면, 보고 있는 빈 [이름 없음] 을 닫는다(내용이 있으면 건드리지 않는다)
        if not (claude:is_open() or codex:is_open() or agy:is_open() or ollama:is_open()) then
          local b = vim.api.nvim_get_current_buf()
          if vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) == "" and not vim.bo[b].modified
            and vim.api.nvim_buf_line_count(b) == 1 and vim.api.nvim_buf_get_lines(b, 0, 1, false)[1] == "" then
            vim.cmd("stopinsert")
            require("config.pane-tabs").close()
          end
          return
        end
        if claude:is_open() then claude:close() end
        if codex:is_open() then codex:close() end
        if agy:is_open() then agy:close() end
        if ollama:is_open() then ollama:close() end
      end
      vim.keymap.set({ "n", "i", "t" }, "<F6>", close_ai, { desc = "AI 패널 닫기 (Claude/Codex/Antigravity/Ollama)" })
      vim.keymap.set("n", "<leader>aa", pick_ai, { desc = "AI 도구 선택 (Claude/Codex/Antigravity/Ollama)" })
      vim.keymap.set("n", "<leader>ac", toggle_claude, { desc = "Claude Code 패널 토글" })
      vim.keymap.set("n", "<leader>ax", toggle_codex, { desc = "Codex 패널 토글" })
      vim.keymap.set("n", "<leader>ag", toggle_agy, { desc = "Antigravity 패널 토글" })
      vim.keymap.set("n", "<leader>ao", toggle_ollama, { desc = "Ollama 패널 토글" })

      -- AI 패널 "안"에 있을 때 Tab으로 다음 도구로 순환 전환(Claude → Codex → Antigravity → Claude...).
      -- 여러 단축키를 외울 필요 없이 Tab 하나로 돌려보다가, 특정 도구로 바로 가고 싶으면 F2로 고른다.
      -- Shift-Tab은 안 쓴다 - Claude Code 자신이 권한 모드 순환(기본/자동승인/plan)에 이미 쓰고 있어서
      -- 가로채면 그 기능이 막힌다. (Tab 키맵은 claude/codex/agy 버퍼에만 걸려서 다른 곳엔 영향 없다.)
      local ai_cycle = {
        { term = claude, toggle = toggle_claude },
        { term = codex, toggle = toggle_codex },
        { term = agy, toggle = toggle_agy },
        { term = ollama, toggle = toggle_ollama },
      }
      local function cycle_ai()
        for i, entry in ipairs(ai_cycle) do
          if entry.term:is_open() then
            ai_cycle[(i % #ai_cycle) + 1].toggle()
            return
          end
        end
        ai_cycle[1].toggle() -- 아무것도 안 열려 있으면 Claude부터
      end

      -- VS Code처럼 "지금 보는 파일"을 AI가 자동으로 알지는 못하지만, claude/codex CLI 모두
      -- "@경로" 를 입력창에 쓰면 그 파일을 읽어서 컨텍스트에 넣는 기능이 있다.
      -- 방금까지 보고 있던(=실제 편집 중인) 파일을 기억해 두고, 패널로 포커스를 옮기는 순간
      -- 자동으로 "@그파일 "을 채워준다. 엔터는 치지 않아 이어서 질문을 타이핑할 수 있다.
      -- 같은 파일을 그 패널에 이미 전달했으면 다시 보내지 않는다 — 안 그러면 패널과 편집 창을
      -- 왔다갔다 할 때마다, 또는 파일을 여러 개 스쳐 지나갈 때마다 입력창에 "@a @b @c ..."가
      -- 계속 쌓여서 질문하려던 내용 앞에 엉뚱한 파일들이 끼어들게 된다.
      -- (추적 자체는 F7 셸도 같이 쓰는 term-util.lua 로 옮겼다.)
      local sent_for = {}

      -- 파일에 에러가 있으면 "@파일" 뒤에 짧게 같이 붙여 보낸다 - 뭐가 문제인지 한 번 더
      -- 설명 안 해도 AI가 바로 보게. 에러만(최대 3개 요약).
      -- 경고까지 포함했었는데, terraform의 "declared but not used" 같은 흔한 경고가 거의 모든
      -- 파일에 끼어 있어서 패널을 열 때마다 안 쓸 내용이 자동으로 채워져 매번 지워야 했다
      -- (실제로 멈추게 하는 건 에러 쪽이라 그것만 남긴다).
      local function diag_summary(bufnr)
        local diags = vim.diagnostic.get(bufnr, { severity = { min = vim.diagnostic.severity.ERROR } })
        if #diags == 0 then return nil end
        local parts = {}
        for i = 1, math.min(3, #diags) do
          local d = diags[i]
          local msg = d.message:gsub("%s+", " ")
          if #msg > 60 then msg = msg:sub(1, 57) .. "..." end
          table.insert(parts, ("L%d: %s"):format(d.lnum + 1, msg))
        end
        return ("(%d개 에러 — %s)"):format(#diags, table.concat(parts, "; "))
      end

      local function attach_file(term, name)
        name = name or term_util.last_file()
        if not name or sent_for[term] == name then return end
        if not term.job_id or term.job_id <= 0 then return end
        local rel = vim.fn.fnamemodify(name, ":~:.")
        local bufnr = vim.fn.bufnr(name)
        local diag = bufnr ~= -1 and diag_summary(bufnr) or nil
        -- 앞에 공백을 하나 둬서, 패널 입력창에 이미 커서/타이핑된 내용이 있어도 그 글자에
        -- "@file.lua"가 바로 이어붙지 않게 한다(빈 입력창이면 무해한 선행 공백만 남는다).
        vim.fn.chansend(term.job_id, " @" .. rel .. (diag and (" " .. diag) or "") .. " ")
        sent_for[term] = name
      end

      -- 어느 패널(claude/codex/agy) 버퍼인지 보고 그 패널에만 @파일을 붙인다.
      -- 기본은 자동 첨부 끔: 패널로 가도 "@파일"을 입력창에 채우지 않는다. 필요할 때만 직접 보낸다
      -- (Space a f = 지금 파일 전달). 예전처럼 자동으로 채우고 싶으면 Space a F 로 켠다(껐다 켰다 가능).
      local function attach_for_buf(buf)
        if not vim.g.pairvim_ai_autoattach then return end
        if buf == claude.bufnr then
          attach_file(claude)
        elseif buf == codex.bufnr then
          attach_file(codex)
        elseif buf == agy.bufnr then
          attach_file(agy)
        end
      end

      -- 수동으로 즉시 전달하고 싶을 때(같은 파일을 다시 언급하고 싶을 때 등)를 위한 단축키는 남겨둔다.
      local function send_file_to_ai()
        local name = vim.api.nvim_buf_get_name(0)
        if name == "" or vim.bo.buftype ~= "" then
          vim.notify("파일이 아닌 창입니다.", vim.log.levels.WARN, { title = "PairVim" })
          return
        end
        local term = claude:is_open() and claude or (codex:is_open() and codex or (agy:is_open() and agy or nil))
        if not term then
          vim.notify("AI 패널이 열려 있지 않습니다. F2 또는 Space a c/x/g 로 먼저 여세요.", vim.log.levels.WARN, { title = "PairVim" })
          return
        end
        sent_for[term] = nil -- 수동 호출은 같은 파일이어도 강제로 다시 보낸다
        attach_file(term, name)
        term:focus()
        vim.cmd("startinsert")
      end
      vim.keymap.set("n", "<leader>af", send_file_to_ai, { desc = "현재 파일을 AI 패널에 전달 (@파일)" })
      vim.keymap.set("n", "<leader>aF", function()
        vim.g.pairvim_ai_autoattach = not vim.g.pairvim_ai_autoattach
        vim.notify(
          "AI 패널로 갈 때 @파일 자동 첨부: " .. (vim.g.pairvim_ai_autoattach and "켜짐" or "꺼짐 (Space a f 로 직접 전달)"),
          vim.log.levels.INFO,
          { title = "PairVim" }
        )
      end, { desc = "AI 패널 @파일 자동 첨부 켜기/끄기" })

      -- 회사에서 프로젝트 바꿀 때마다 "git 히스토리 보고 기술/작업 내용 정리해줘"를 손으로 치던 것을
      -- 단축키/시작 화면 바로가기 하나로. 열려 있는 패널이 있으면 그걸 쓰고, 없으면 평소 이 용도로
      -- 쓰던 Codex를 새로 연다. 새로 여는 경우 codex 프로세스가 뜰 때까지(job_id가 생길 때까지)
      -- 잠깐 기다렸다가 보낸다 - 너무 일찍 chansend 하면 아직 터미널 job이 준비 전이라 씹힌다.
      -- 기술 변경/작업 내용만으로는 부족해서(코드 정리할 거리, 다음에 할 일, 위험도, 공유용 요약까지
      -- 같이 보고 싶다고 함) 항목을 늘렸다. 항목 목록은 여기 한 곳에만 둔다 - 범위(scope) 문구는
      -- config/git_history.lua 가 "최근" 대 "커밋 X 이후"로 갈아 끼운다.
      local git_history_request = table.concat({
        "1) 기술적인 변경 사항과 작업 내용",
        "2) 코드 변경에 대한 자세한 설명 (무엇을, 왜 그렇게 바꿨는지)",
        "3) 코드 정리/리팩토링이 필요해 보이는 부분",
        "4) 새로 배운 패턴/기술 (나중에 참고할 학습 포인트)",
        "5) 보안/권한 관련 변경 (IAM, 보안 그룹, 시크릿 등 - 있으면 따로 강조)",
        "6) 문서화가 필요해 보이는 변경 (README/Notion/Obsidian 업데이트 필요 여부)",
        "7) 의존성/버전 변경 (패키지, Terraform provider 등 버전 업/다운그레이드)",
        "8) 후속으로 처리해야 할 일(TODO)",
        "9) 위험도·영향 범위 (무엇이 깨질 수 있는지, 롤백 방법)",
        "10) 팀에 보고/공유할 수 있는 요약 (불릿 형태)",
        "11) 트러블슈팅 기록 (증상 → 원인 → 해결, fix 커밋이나 여러 번 고친 흔적 위주)",
        "12) 적용·검증이 안 된 것 (배포/terraform apply/테스트 여부를 git만으로 알 수 없으면 '확인 필요'로 표시)",
        "13) 성과로 남길 만한 것 (문제, 내가 한 일, 효과 - 평가/이력서용 본인 기록)",
      }, "\n")
      local function send_prompt(term, prompt)
        if not term.job_id or term.job_id <= 0 then return end
        vim.fn.chansend(term.job_id, prompt .. "\r")
      end
      local function summarize_git_history()
        -- 어떤 AI 로 정리할지 먼저 고르게 한다. (build_prompt 는 부르는 순간 "여기까지 요청함"을 기록하므로
        -- 고르기 전에 부르면 취소해도 다음에 "새 커밋 없음"이 된다 - 반드시 고른 뒤에 부른다.)
        local choices = {
          { label = "Claude Code", term = claude, toggle = toggle_claude, wait = 1500 },
          { label = "Codex", term = codex, toggle = toggle_codex, wait = 0 },
          { label = "Antigravity", term = agy, toggle = toggle_agy, wait = 1500 },
        }
        local labels = {}
        for _, c in ipairs(choices) do
          labels[#labels + 1] = c.term:is_open() and (c.label .. " (열려 있음)") or c.label
        end
        vim.ui.select(labels, { prompt = "git 히스토리 정리 - AI 선택" }, function(_, idx)
          if not idx then return end
          local pick = choices[idx]
          -- 저장소별로 마지막에 정리를 요청한 커밋을 기억해 뒀다가, 그 이후 커밋만 보라고 범위를
          -- 명확히 짚어준다(그래야 AI 세션이 새로 시작돼도 매번 전체를 다시 정리하지 않는다).
          -- 새 커밋이 없으면 아예 패널을 열지 않고 알림만 띄운다.
          local prompt, skip_reason = require("config.git_history").build_prompt(git_history_request)
          if not prompt then
            vim.notify(skip_reason or "보낼 내용이 없습니다.", vim.log.levels.INFO, { title = "PairVim" })
            return
          end
          local term = pick.term
          if term:is_open() then
            term:focus()
            vim.cmd("startinsert")
            send_prompt(term, prompt)
            return
          end
          pick.toggle()
          -- 패널이 막 뜬 직후에 보내면 씹힌다: 터미널 job 이 생길 때까지 기다리고, 화면형 CLI(Claude 등)는
          -- 입력창이 준비될 때까지 조금 더 기다렸다가 보낸다.
          local tries = 0
          local function try_send()
            tries = tries + 1
            if term.job_id and term.job_id > 0 then
              vim.defer_fn(function() send_prompt(term, prompt) end, pick.wait)
            elseif tries < 20 then
              vim.defer_fn(try_send, 300)
            end
          end
          vim.defer_fn(try_send, 300)
        end)
      end
      vim.keymap.set("n", "<leader>ah", summarize_git_history, { desc = "git 히스토리 보고 작업 정리 요청" })
      require("config.ai_actions").summarize_git_history = summarize_git_history

      vim.api.nvim_create_autocmd("TermOpen", {
        pattern = "term://*",
        callback = function()
          -- Esc 는 Claude Code(중단)·vi 가 쓰므로 가로채지 않는다. 노멀 모드로 나갈 때는 F8 (또는 기본 Ctrl-\ Ctrl-n)
          vim.keymap.set("t", "<F8>", [[<C-\><C-n>]], { buffer = 0, desc = "터미널 노멀 모드로 빠져나가기" })
          vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], { buffer = 0, desc = "왼쪽 창으로 이동" })
          vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], { buffer = 0, desc = "아래 창으로 이동" })
          vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], { buffer = 0, desc = "위 창으로 이동" })
          vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], { buffer = 0, desc = "오른쪽 창으로 이동" })
          -- 마우스로 패널 안을 클릭하면(창 전환이 아니라 같은 창 안에서 클릭) BufEnter/WinEnter가
          -- 안 터져서 노멀 모드로 남는다 - 클릭 위치로 커서는 가는데 타이핑이 안 먹힌다. 클릭 직후
          -- 바로 입력 모드로 들어가게 한다.
          vim.keymap.set("n", "<LeftRelease>", "<LeftRelease>i", { buffer = 0, desc = "클릭하면 바로 입력 모드" })
          -- 패널을 처음 열 때는(재진입이 아니라 새로 뜰 때) 아래 BufEnter/WinEnter 쪽이 아니라
          -- 여기서 한 번 붙여준다 — 처음 열릴 때는 버퍼가 term:// 이름을 갖기 전에 창 포커스가
          -- 먼저 옮겨져서 BufEnter/WinEnter(term://*) 쪽이 못 잡는다.
          -- job_id는 termopen()이 "반환"할 때 채워지는데 TermOpen은 그 호출 안에서(반환 전에)
          -- 터지므로, 지금 당장 읽으면 아직 nil이라 chansend가 "Invalid argument"로 죽는다.
          -- 한 틱 뒤로 미뤄서 termopen()이 다 끝난 뒤에 읽는다.
          local buf = vim.api.nvim_get_current_buf()
          -- Tab 순환 전환은 claude/codex/agy 버퍼에서만 건다 - F7 셸이나 파이썬 실행 패널까지
          -- 다 걸리면 거기서도 Tab이 Claude/Codex 쪽으로 튀어버린다.
          if buf == claude.bufnr or buf == codex.bufnr or buf == agy.bufnr or buf == ollama.bufnr then
            vim.keymap.set({ "n", "t" }, "<Tab>", cycle_ai, { buffer = buf, desc = "다음 AI 도구로 순환 전환" })
          end
          vim.schedule(function()
            attach_for_buf(buf)
          end)
        end,
      })

      -- 다른 창으로 갔다가 터미널 창으로 돌아오면 노멀 모드로 남아 키가 Claude/Codex에 전달되지 않는다.
      -- 터미널 버퍼에 들어올 때마다 입력 모드로 되돌린다. (Esc로 일부러 노멀 모드에 간 경우는 창 이동 전까지 유지)
      vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
        pattern = "term://*",
        callback = function()
          if vim.bo.buftype == "terminal" then
            -- 이벤트 안에서 바로 호출하면 창 이동 명령이 끝나면서 무시되므로 다음 틱에 실행한다
            vim.schedule(function()
              if vim.bo.buftype ~= "terminal" then return end
              attach_for_buf(vim.api.nvim_get_current_buf())
              if vim.fn.mode() == "n" then
                vim.cmd("startinsert")
              end
            end)
          end
        end,
      })
    end,
  },
}
