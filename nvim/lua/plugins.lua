return {
  {
    "echasnovski/mini.surround",
    version = "*",
    event = "VeryLazy",
    opts = {
      custom_surroundings = {
        T = {
          input = function() return { "{`", "`}" } end,
          output = { left = "{`", right = "`}" },
        },
      },
    },
  },
  {
    "chrisgrieser/nvim-spider",
    keys = {
      { "w", function() require("spider").motion("w") end, mode = { "n", "o", "x" } },
      { "e", function() require("spider").motion("e") end, mode = { "n", "o", "x" } },
      { "b", function() require("spider").motion("b") end, mode = { "n", "o", "x" } },
    },
  },
}
