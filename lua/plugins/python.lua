-- Python LSP tuning for large, dynamic, Docker/PDM-based repos:
--   * Auto-detects local .venv / venv / PDM interpreter (including git worktrees' main repo)
--   * Resolves local sibling packages (e.g. ../python-flask-armrest) and PEP 582 __pypackages__
--     via python.analysis.extraPaths so autocomplete & go-to-definition work even without
--     re-installing locally or when running inside Docker
--   * Keeps Pyright fast and quiet (basic type checking, openFilesOnly, Ruff owns imports)
--   * Disables heavy LSP folding ranges on large files

local uv = vim.uv or vim.loop

local function is_file(path)
  local stat = path and uv.fs_stat(path)
  return stat and stat.type == "file"
end

local function is_dir(path)
  local stat = path and uv.fs_stat(path)
  return stat and stat.type == "directory"
end

local function add_package_path(paths, seen, dir)
  if not is_dir(dir) then
    return
  end
  local target = is_dir(dir .. "/src") and (dir .. "/src") or dir
  target = vim.fs.normalize(target)
  if not seen[target] then
    seen[target] = true
    paths[#paths + 1] = target
  end
end

---Resolve the main repo root if `root_dir` is a git worktree.
---@param root_dir string
---@return string|nil
local function main_worktree_root(root_dir)
  local dot_git = root_dir .. "/.git"
  if not is_file(dot_git) then
    return nil
  end
  local ok, lines = pcall(vim.fn.readfile, dot_git, "", 1)
  if not ok or not lines[1] then
    return nil
  end
  local gitdir = lines[1]:match("^gitdir:%s*(.+)$")
  if not gitdir then
    return nil
  end
  if not vim.startswith(gitdir, "/") then
    gitdir = vim.fs.normalize(root_dir .. "/" .. gitdir)
  end
  -- Worktree gitdir looks like <main>/.git/worktrees/<name>
  local main_root = gitdir:match("^(.-)/%.git/worktrees/")
  return main_root
end

---Find the best local Python interpreter for `root_dir`, skipping broken/Docker paths.
---@param root_dir string
---@return string|nil
local function find_python(root_dir)
  if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
    local py = vim.env.VIRTUAL_ENV .. "/bin/python"
    if is_file(py) then
      return py
    end
  end

  local search_roots = { root_dir }
  local main_root = main_worktree_root(root_dir)
  if main_root then
    search_roots[#search_roots + 1] = main_root
  end

  for _, dir in ipairs(search_roots) do
    for _, rel in ipairs({ ".venv/bin/python", "venv/bin/python" }) do
      local py = dir .. "/" .. rel
      if is_file(py) then
        return py
      end
    end

    -- PDM stores the chosen interpreter in .pdm-python, but in Docker setups it
    -- often points to a container path like /app/.venv/bin/python — only use it
    -- if it actually exists on the host.
    local pdm_file = dir .. "/.pdm-python"
    if is_file(pdm_file) then
      local ok, lines = pcall(vim.fn.readfile, pdm_file, "", 1)
      if ok and lines[1] then
        local py = vim.trim(lines[1])
        if py ~= "" and is_file(py) then
          return py
        end
      end
    end
  end

  return nil
end

---Discover extraPaths from PDM __pypackages__, local path deps, and sibling repos
---referenced in pyproject.toml (e.g. ../python-flask-armrest).
---@param root_dir string
---@return string[]
local function find_extra_paths(root_dir)
  local paths = {}
  local seen = {}

  -- 1. PDM PEP 582 __pypackages__/<ver>/lib
  local pypkgs = root_dir .. "/__pypackages__"
  if is_dir(pypkgs) then
    for _, lib in ipairs(vim.fn.glob(pypkgs .. "/*/lib", false, true)) do
      if is_dir(lib) and not seen[lib] then
        seen[lib] = true
        paths[#paths + 1] = lib
      end
    end
  end

  -- 2. Parse pyproject.toml for local file:// deps and git repo sibling checkouts
  local pyproject = root_dir .. "/pyproject.toml"
  if is_file(pyproject) then
    local ok, lines = pcall(vim.fn.readfile, pyproject)
    if ok then
      local parents = { vim.fs.dirname(root_dir) }
      local main_root = main_worktree_root(root_dir)
      if main_root then
        local main_parent = vim.fs.dirname(main_root)
        if main_parent and main_parent ~= parents[1] then
          parents[#parents + 1] = main_parent
        end
      end

      for _, line in ipairs(lines) do
        -- Local path deps: file:///${PROJECT_ROOT}/subpath or file:///abs/path
        local rel_dep = line:match("file:///[$]{?PROJECT_ROOT}?/([^\"'%s]+)")
        if rel_dep then
          add_package_path(paths, seen, root_dir .. "/" .. rel_dep)
        end

        -- Git URL deps: .../repo-name.git -> check sibling ../repo-name
        local repo_name = line:match("/([%w%._%-]+)%.git")
        if repo_name then
          for _, parent in ipairs(parents) do
            add_package_path(paths, seen, parent .. "/" .. repo_name)
          end
        end
      end
    end
  end

  return paths
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- Disable LSP folding ranges to avoid lag on 5k-8k line files (uses fast indent/TS folds)
      folds = { enabled = false },
      servers = {
        pyright = {
          root_markers = {
            "pyrightconfig.json",
            "pyproject.toml",
            "pdm.lock",
            ".pdm.toml",
            "setup.py",
            "setup.cfg",
            "requirements.txt",
            "Pipfile",
            ".git",
          },
          before_init = function(_, config)
            local root = config.root_dir
            if not root or root == "" then
              return
            end

            config.settings = config.settings or {}
            config.settings.python = config.settings.python or {}
            config.settings.python.analysis = config.settings.python.analysis or {}

            -- Auto-detect local virtualenv if not explicitly set
            if not config.settings.python.pythonPath then
              local py = find_python(root)
              if py then
                config.settings.python.pythonPath = py
              end
            end

            -- Merge sibling custom packages & __pypackages__ into extraPaths
            local discovered = find_extra_paths(root)
            if #discovered > 0 then
              local existing = config.settings.python.analysis.extraPaths or {}
              local merged = vim.deepcopy(existing)
              local seen = {}
              for _, p in ipairs(merged) do
                seen[p] = true
              end
              for _, p in ipairs(discovered) do
                if not seen[p] then
                  seen[p] = true
                  merged[#merged + 1] = p
                end
              end
              config.settings.python.analysis.extraPaths = merged
            end
          end,
          settings = {
            pyright = {
              -- Let Ruff handle import organization
              disableOrganizeImports = true,
            },
            python = {
              analysis = {
                -- "basic" cuts dynamic Flask/SQLAlchemy false positives vs "standard"
                typeCheckingMode = "basic",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
                -- Docker-only repos often lack local pip installs; keep missing
                -- imports as soft warnings instead of walls of red errors
                diagnosticSeverityOverrides = {
                  reportMissingImports = "warning",
                  reportMissingModuleSource = "none",
                },
              },
            },
          },
        },
        ruff = {
          root_markers = {
            "pyproject.toml",
            "ruff.toml",
            ".ruff.toml",
            "pdm.lock",
            ".pdm.toml",
            ".git",
          },
          cmd_env = { RUFF_TRACE = "off" },
        },
      },
    },
  },
}
