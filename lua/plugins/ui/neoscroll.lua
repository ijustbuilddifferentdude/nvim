---@type LazyPluginSpec
return {
  {
    "karb94/neoscroll.nvim",
    event = "WinScrolled",
    config = function()
      require("neoscroll").setup {
        easing_function = "quadratic", -- smooth, but responsive
      }
    end,
  },
}
