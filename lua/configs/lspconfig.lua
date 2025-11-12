require("nvchad.configs.lspconfig").defaults()

local function apply_python_venv(client)
  if client.name ~= "pyright" then
    return
  end

  local function find_python_venv()
    local cwd = vim.fn.getcwd()
    local candidates = { "venv", ".venv", "env", ".env" }

    for _, name in ipairs(candidates) do
      local path = string.format("%s/%s/bin/python", cwd, name)
      if vim.fn.executable(path) == 1 then
        return path
      end
    end
    return nil
  end

  local venv = find_python_venv()

  if venv then
    client.config.settings = client.config.settings or {}
    client.config.settings.python = client.config.settings.python or {}
    client.config.settings.python.pythonPath = venv

    client.notify("workspace/didChangeConfiguration", { settings = client.config.settings })
    vim.notify("Используется виртуальное окружение: " .. venv, vim.log.levels.INFO)
  else
    vim.notify("venv не найден, используется системный Python", vim.log.levels.WARN)
  end
end

local servers = { "html", "cssls", "ts_ls", "lua_ls", "pyright" }

vim.lsp.enable(servers)

vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Enable inlay hints and semantic highlighting on LSP attach",
  callback = function(args)
    local bufnr = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    if client then
      require("nvchad.configs.lspconfig").on_attach(client, bufnr)
      apply_python_venv(client)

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
