-- Quick escape from insert mode
vim.keymap.set("i", "jj", "<ESC>", { silent = true })

local map = vim.keymap.set

-- Keep the cursor centered while jumping around
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev search result (centered)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

-- Join lines without moving the cursor
map("n", "J", "mzJ`z", { desc = "Join line (keep cursor)" })

-- Paste over a visual selection without clobbering the register
map("x", "p", [["_dP]], { desc = "Paste (keep register)" })

-- Jump to a directory via zoxide
map("n", "<leader>fz", function()
  require("snacks").picker.zoxide()
end, { desc = "Find directory (zoxide)" })
