return {
  "folke/snacks.nvim",
  opts = {
    -- Disable animated scrolling (avoids lag on large files and fighting zz centering)
    scroll = { enabled = false },
    -- Debounce LSP documentHighlight requests slightly more on big files
    words = { debounce = 400 },
    -- Keep pickers clean even when toggling hidden files (<a-h>)
    picker = {
      sources = {
        files = { exclude = { ".venv", "__pycache__", "node_modules" } },
        grep = { exclude = { ".venv", "__pycache__", "node_modules" } },
      },
    },
  },
}
