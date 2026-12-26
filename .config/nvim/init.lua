vim.g.mapleader = " "
local indent = { "shiftwidth", "tabstop", "softtabstop" }
for _, opt in ipairs(indent) do vim.o[opt] = 2 end
for opt, val in pairs({ signcolumn = "yes", updatetime = 50, winborder = "bold",
  complete = "o,.,w,b,u,t", completeopt = "menu,menuone,popup,fuzzy,noinsert,pathopt" }) do vim.o[opt] = val end
vim.opt.path:append({ "**", "**/.*/**" })
vim.opt.wildoptions:append({ "fuzzy" })
for _, opt in ipairs({ "cursorcolumn", "cursorline", "expandtab", "ignorecase", "incsearch", "list", "number",
  "shiftround", "smartcase", "smartindent", "smoothscroll", "undofile", }) do vim.o[opt] = true end
vim.o.swapfile = false

vim.cmd("packadd nvim.undotree | colorscheme habamax")
for name, val in pairs({ Normal = { bg = "none" }, NormalFloat = { bg = "none" },
  FloatBorder = { fg = "#3f3f3f", bg = "none" } }) do vim.api.nvim_set_hl(0, name, val) end

vim.filetype.add({
  pattern = { [".*/templates/.*%.tpl"] = "helm", [".*/templates/.*%.ya?ml"] = "helm",
    [".*%.ya?ml%.tmpl"] = "helm", ["helmfile.*%.ya?ml"] = "helm",
    [".*%.conf$"] = "nginx", [".*%.conf%.tmpl"] = "nginx", },
})

vim.lsp.enable({ "basedpyright", "bashls", "clangd", "dockerls", "gopls", "helm_ls",
  "jsonls", "lua_ls", "marksman", "ruff", "terraformls", "tflint", "yamlls", "taplo" })

vim.pack.add(vim.tbl_map(function(repo)
  return { src = "https://github.com/" .. repo }
end, { "romus204/tree-sitter-manager.nvim", "olexsmir/gopher.nvim", "neovim/nvim-lspconfig", "mason-org/mason.nvim",
  "owallb/mason-auto-install.nvim", "nvim-mini/mini.diff", "stevearc/conform.nvim", "nvim-mini/mini.pick"
}))

vim.keymap.set({ "n", "v" }, "<leader>y", '"+y')
vim.keymap.set({ "n", "v" }, "<leader>P", '"+P')
vim.keymap.set("n", "<leader>t", [[<cmd>%s/\s\+$//e | noh<cr>]], { silent = true })
vim.keymap.set("n", "<leader>s", vim.lsp.buf.document_symbol, { silent = true })
vim.keymap.set("n", "<leader>S", vim.lsp.buf.workspace_symbol, { silent = true })
vim.keymap.set("n", "<leader>d", vim.diagnostic.setqflist, { silent = true })
vim.keymap.set("n", "<leader>g", require("mini.diff").toggle_overlay, { silent = true })
vim.keymap.set("n", "<leader>/", ":Pick grep<cr>", { silent = true })
vim.keymap.set("n", "<leader><leader>", function() MiniPick.builtin.cli({
  command = { 'rg', '--files', '--hidden', '--no-ignore', '-g', '!{.git,node_modules,vendor,.venv}/*' } }) end, { silent = true })
vim.keymap.set("n", "<leader>=", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, { callback = function() vim.hl.hl_op({ timeout = 400 }) end })
vim.api.nvim_create_autocmd("FileType", { callback = function(ev)
  local ft = ev.match
  if ft == "go" then
    require("gopher").setup({ gotag = { transform = "camelcase" } })
    vim.bo[ev.buf].expandtab = false
  elseif ft == "python" then
    for _, opt in ipairs(indent) do vim.bo[ev.buf][opt] = 4 end
  elseif vim.tbl_contains({ "javascript", "typescript", "json", "jsonc", "yaml", "markdown", "css", "html" }, ft) then
    vim.bo[ev.buf].formatprg = "prettier --stdin-filepath %"
  end
end })

require("tree-sitter-manager").setup({ auto_install = true, ensure_installed = { "gotmpl" } })
for _, mod in ipairs({ "mini.diff", "mini.pick", "mason" }) do require(mod).setup() end
require("conform").setup({ formatters_by_ft = { go = { "goimports" } } })
require("mason-auto-install").setup { packages = { "basedpyright", "bash-language-server",
  "docker-language-server", "json-lsp", "gopls", "helm-ls", "yaml-language-server", "clangd",
  "lua-language-server", "marksman", "prettier", "ruff", "taplo", "terraform-ls", "tflint", },
}
