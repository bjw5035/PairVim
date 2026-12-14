-- terraform_fmt는 스타일(들여쓰기 등)만 맞추고 실제 문제(미사용 변수, deprecated 문법 등)는 못 잡는다.
-- tflint를 붙여서 저장할 때 그런 것까지 진단(vim.diagnostic)으로 띄운다 - trouble 목록과 AI 패널
-- 자동 첨부(@file 뒤 에러/경고 요약) 양쪽에 새 키맵 없이 그대로 얹힌다.
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function() require("config.mason-util").ensure_pkg("tflint") end,
})

-- nvim-lint 기본 tflint 는 `--recursive` 라서, 파일을 열거나 저장할 때마다 저장소 전체의 모든 모듈 폴더를
-- 훑는다. 큰 인프라 저장소에서는 검사가 겹겹이 쌓여 tflint 가 수십~수백 개 떠서 PC 가 통째로 느려졌다.
-- 그래서 (1) 열어 둔 파일이 있는 폴더만 검사하고(--chdir), (2) 다른 tflint 가 이미 돌고 있으면 건너뛴다.
local function tflint_running()
  local ok, lint = pcall(require, "lint")
  if not ok then return false end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) and vim.tbl_contains(lint.get_running(b), "tflint") then
      return true
    end
  end
  return false
end

-- 파일이 있는 폴더에서 위로 올라가며 .tflint.hcl 을 찾는다(--chdir 를 쓰면 저장소 루트의 설정을 못 찾기 때문).
local function find_config(dir)
  local hit = vim.fs.find(".tflint.hcl", { path = dir, upward = true })[1]
  return hit
end

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        terraform = { "tflint" },
        tf = { "tflint" },
      },
      linters = {
        tflint = {
          -- 다른 tflint 가 이미 돌고 있으면 새로 시작하지 않는다(겹쳐서 쌓이는 것 방지).
          condition = function(ctx)
            return vim.fn.executable("tflint") == 1 and not tflint_running() and ctx.dirname ~= ""
          end,
          args = {
            "--format=json",
            function()
              return "--chdir=" .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h")
            end,
            function()
              local cfg = find_config(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h"))
              return cfg and ("--config=" .. cfg) or nil
            end,
          },
          -- --chdir 로 검사하면 진단의 파일 이름이 그 폴더 기준이라 파일 이름(basename)으로 비교한다.
          parser = function(output, bufnr)
            local ok, decoded = pcall(vim.json.decode, output)
            if not ok or type(decoded) ~= "table" then return {} end
            local sev = {
              warning = vim.diagnostic.severity.WARN,
              ["error"] = vim.diagnostic.severity.ERROR,
              notice = vim.diagnostic.severity.INFO,
            }
            local base = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
            local diagnostics = {}
            for _, issue in ipairs(decoded.issues or {}) do
              if issue.range and vim.fn.fnamemodify(issue.range.filename, ":t") == base then
                table.insert(diagnostics, {
                  lnum = tonumber(issue.range.start.line) - 1,
                  end_lnum = tonumber(issue.range["end"].line) - 1,
                  col = tonumber(issue.range.start.column) - 1,
                  end_col = tonumber(issue.range["end"].column) - 1,
                  severity = sev[issue.rule.severity],
                  source = "tflint",
                  message = string.format("%s (%s)\nReference: %s", issue.message, issue.rule.name, issue.rule.link),
                })
              end
            end
            return diagnostics
          end,
        },
      },
    },
  },
}
