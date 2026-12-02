-- 여러 폴더에 흩어진 파일(main.tf/variables.tf/values.yaml 등)을 번호로 등록해두고
-- Alt+숫자 한 번에 바로 전환한다. Telescope 최근 파일과 달리 "내가 직접 고정한" 파일만 남는다.
return {
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "<leader>ma", function() require("harpoon"):list():add() end, desc = "하포인트: 현재 파일 등록" },
      {
        "<leader>mm",
        function()
          local harpoon = require("harpoon")
          harpoon.ui:toggle_quick_menu(harpoon:list())
        end,
        desc = "하포인트: 목록/수정",
      },
      { "<leader>mn", function() require("harpoon"):list():next() end, desc = "하포인트: 다음" },
      { "<leader>mp", function() require("harpoon"):list():prev() end, desc = "하포인트: 이전" },
      { "<A-1>", function() require("harpoon"):list():select(1) end, desc = "하포인트 1로 이동" },
      { "<A-2>", function() require("harpoon"):list():select(2) end, desc = "하포인트 2로 이동" },
      { "<A-3>", function() require("harpoon"):list():select(3) end, desc = "하포인트 3로 이동" },
      { "<A-4>", function() require("harpoon"):list():select(4) end, desc = "하포인트 4로 이동" },
    },
  },
}
