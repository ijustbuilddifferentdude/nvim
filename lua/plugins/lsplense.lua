---@type LazyPluginSpec
return {
  "VidocqH/lsp-lens.nvim",
  event = "LspAttach",
  config = function()
    require("lsp-lens").setup {
      enable = true,
      sections = {
        definition = true,
        references = true,
        implementation = true,
      },
    }
  end,
}
