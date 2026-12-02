-- gitsigns 변경 블록(<leader>gh*)은 파일 하나, 현재 상태 기준이라 "이번 커밋/브랜치 전체에서
-- 뭐가 바뀌었는지"는 한눈에 안 보인다. diffview는 바뀐 파일 목록 + 나란히 비교 뷰를 보여줘서
-- 인프라 변경을 push하기 전에 전체를 훑어보기 좋다.
return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "변경 사항 리뷰 (Diffview)" },
      { "<leader>gD", "<cmd>DiffviewFileHistory %<cr>", desc = "현재 파일 히스토리 (Diffview)" },
    },
    opts = {},
  },
}
