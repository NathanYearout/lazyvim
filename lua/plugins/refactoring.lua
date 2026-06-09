return {
  -- refactoring.nvim dropped plenary in favor of lewis6991/async.nvim and now
  -- does `require "async"`. The LazyVim extra still only lists plenary, so we
  -- add the missing dependency here.
  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
      "lewis6991/async.nvim",
    },
  },
}
