-- Send code to a live REPL (IPython for Python, falling back to python3).
--
--   <leader>i  -> REPL menu (which-key)
--     ir  open REPL          iR  restart REPL        iq  quit REPL
--     is  send selection     il  send line          if  send file
--     ic  clear REPL screen
return {
  "Vigemus/iron.nvim",
  ft = { "python", "lua", "sh", "javascript", "typescript" },
  keys = {
    { "<leader>i", "", desc = "+repl", mode = { "n", "x" } },
    { "<leader>ir", "<cmd>IronRepl<cr>", desc = "Open REPL" },
    { "<leader>iR", "<cmd>IronRestart<cr>", desc = "Restart REPL" },
    { "<leader>if", "<cmd>IronFocus<cr>", desc = "Focus REPL" },
    {
      "<leader>is",
      function()
        require("iron.core").visual_send()
      end,
      mode = "x",
      desc = "Send selection",
    },
    {
      "<leader>il",
      function()
        require("iron.core").send_line()
      end,
      desc = "Send line",
    },
    {
      "<leader>iF",
      function()
        require("iron.core").send_file()
      end,
      desc = "Send file",
    },
    {
      "<leader>iq",
      function()
        require("iron.core").close_repl()
      end,
      desc = "Quit REPL",
    },
    {
      "<leader>ic",
      function()
        require("iron.core").send(nil, string.char(12))
      end,
      desc = "Clear REPL screen",
    },
  },
  config = function()
    local common = require("iron.fts.common")
    require("iron.core").setup({
      config = {
        scratch_repl = true,
        repl_definition = {
          python = {
            command = function()
              local has_ipython = vim.fn.executable("ipython") == 1
              return has_ipython and { "ipython", "--no-autoindent" } or { "python3" }
            end,
            format = common.bracketed_paste_python,
          },
          sh = { command = { "bash" } },
        },
        repl_open_cmd = require("iron.view").split.vertical.botright(0.4),
      },
      -- keymaps handled by the lazy `keys` table above
      keymaps = {},
      highlight = { italic = true },
      ignore_blank_lines = true,
    })
  end,
}
