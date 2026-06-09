-- Curated collection of popular colorschemes, plus persistence for LazyVim's
-- built-in picker.
--
--   <leader>uC  -> LazyVim's colorscheme picker (live preview) — bound by LazyVim
--
-- LazyVim's picker doesn't remember your choice, so the autocmd below saves it
-- and the LazyVim opts at the bottom restore it on the next launch. All themes
-- are installed up front (they're just highlight tables, so they're cheap),
-- which lets the picker preview and apply any of them instantly.

local persist_file = vim.fn.stdpath("state") .. "/last_colorscheme.txt"

local function load_persisted()
  local ok, lines = pcall(vim.fn.readfile, persist_file)
  if ok and lines[1] and lines[1] ~= "" then
    return lines[1]
  end
end

-- Remember the colorscheme whenever it changes (including via the picker).
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("persist_colorscheme", { clear = true }),
  callback = function(ev)
    if ev.match and ev.match ~= "" then
      pcall(vim.fn.writefile, { ev.match }, persist_file)
    end
  end,
})

return {
  -- The theme buffet.
  { "folke/tokyonight.nvim" },
  { "rebelot/kanagawa.nvim" },
  { "catppuccin/nvim", name = "catppuccin" },
  { "rose-pine/neovim", name = "rose-pine" },
  { "kepano/flexoki-neovim", name = "flexoki" },
  { "ellisonleao/gruvbox.nvim" },
  { "sainnhe/gruvbox-material" },
  { "sainnhe/everforest" },
  { "sainnhe/sonokai" },
  { "sainnhe/edge" },
  { "EdenEast/nightfox.nvim" },
  { "navarasu/onedark.nvim" },
  { "olimorris/onedarkpro.nvim" },
  { "shaunsingh/nord.nvim" },
  { "rmehri01/onenord.nvim" },
  { "projekt0n/github-nvim-theme" },
  { "Mofiqul/dracula.nvim" },
  { "Mofiqul/vscode.nvim" },
  { "nyoom-engineering/oxocarbon.nvim" },
  { "bluz71/vim-moonfly-colors", name = "moonfly" },
  { "bluz71/vim-nightfly-colors", name = "nightfly" },
  { "tiagovla/tokyodark.nvim" },
  { "ramojus/mellifluous.nvim" },
  { "comfysage/evergarden" },

  -- Apply the remembered colorscheme on startup (default: kanagawa-wave).
  {
    "LazyVim/LazyVim",
    opts = function(_, opts)
      opts.colorscheme = load_persisted() or "kanagawa-wave"
    end,
  },
}
