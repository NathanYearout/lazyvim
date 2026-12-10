return {
  {
    "nvimdev/dashboard-nvim",
    enabled = false,
  },

  {
    "snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = table.concat({
            "*",
            "/ \\",
            "/ o \\",
            "/_   _\\",
            "/  *\\",
            "/ o   \\",
            "/_  *  _\\",
            "/ *  o\\",
            "/  o  * \\",
            "/ o   *   \\",
            "/___________\\",
            "| |",
            "[=]  |_|  [=]",
            "",
            "*  Merry Christmas  *",
          }, "\n"),
        },
        formats = {
          key = function(item)
            return { { "[", hl = "special" }, { item.key, hl = "key" }, { "]", hl = "special" } }
          end,
        },
        sections = {
          { section = "header", padding = 1 },
          { title = "MRU", padding = 1 },
          { section = "recent_files", limit = 8, padding = 1 },
          { title = "MRU ", file = vim.fn.fnamemodify(".", ":~"), padding = 1 },
          { section = "recent_files", cwd = true, limit = 8, padding = 1 },
          { title = "Sessions", padding = 1 },
          { section = "projects", padding = 1 },
          { title = "Bookmarks", padding = 1 },
          { section = "keys" },
        },
      },
    },
  },
}
