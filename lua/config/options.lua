-- Options are automatically loaded before lazy.nvim startup
-- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- LazyVim already sets sensible defaults; only the deltas live here.

-- Extra breathing room above/below the cursor (LazyVim default is 4)
vim.opt.scrolloff = 8

-- Don't auto-reformat whole legacy files on save (<leader>cf formats on demand, <leader>uf toggles)
vim.g.autoformat = false

-- Prevent ~/.local/state/nvim/lsp.log from growing unboundedly
vim.lsp.log.set_level("error")
