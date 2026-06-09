-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

local function augroup(name)
  return vim.api.nvim_create_augroup("custom_" .. name, { clear = true })
end

-- Prose mode for writing: soft wrap at word boundaries + spell check
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("prose"),
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
  end,
})

-- Show the ruff/black line-length guide in Python files
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("python_ruler"),
  pattern = "python",
  callback = function()
    vim.opt_local.colorcolumn = "88"
  end,
})
