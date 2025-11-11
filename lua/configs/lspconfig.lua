require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls", "ts_ls", "lua_ls", "pyright" }

vim.lsp.enable(servers)

vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Enable inlay hints and semantic highlighting on LSP attach",
  callback = function(args)
    local bufnr = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    if client then
      require("nvchad.configs.lspconfig").on_attach(client, bufnr)

      if client.supports_method and client:supports_method "textDocument/inlayHint" then
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
      end

      if client.supports_method and client:supports_method "textDocument/semanticTokens/full" then
        local augroup = vim.api.nvim_create_augroup("SemanticTokens_" .. bufnr, { clear = true })
        vim.api.nvim_create_autocmd({ "TextChanged", "InsertLeave" }, {
          group = augroup,
          buffer = bufnr,
          callback = function()
            pcall(vim.lsp.semantic_tokens.force_refresh, bufnr)
          end,
        })
        pcall(vim.lsp.semantic_tokens.start, bufnr, client.id)
      end
    end
  end,
})
