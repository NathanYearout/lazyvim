return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    filesystem = {
      -- Avoid libuv/inotify churn in large repos with Docker/test writes (press R to refresh)
      use_libuv_file_watcher = false,
      filtered_items = {
        never_show = {
          "__pycache__",
          ".pytest_cache",
          ".ruff_cache",
          ".mypy_cache",
        },
      },
    },
    window = {
      position = "right",
    },
  },
}
