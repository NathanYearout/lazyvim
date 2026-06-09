# My LazyVim Setup

My personal [LazyVim](https://github.com/LazyVim/LazyVim) config — clean, fast, and minimal.  
Focused on a smooth editing experience without bloat. Adds plugins I use regularly.

## Features
- Minimal UI, fast startup
- LSP, formatting, and Git integration
- Sensible keymaps and defaults
- Custom theme (I change this from time-to-time to keep things fresh to me)

## Install

Linux:
```bash
git clone https://github.com/NathanYearout/lazyvim.git ~/.config/nvim
nvim
```

Windows:
```bash
git clone https://github.com/NathanYearout/lazyvim.git $env:LOCALAPPDATA\nvim
nvim
```

## Customize
- Edit `init.lua` for general settings
- Add plugins or keymaps in `lua/`

## Requirements
- [Neovim](https://neovim.io) 0.12+ (required by refactoring.nvim)
- Git
- Zoxide
- A Nerd Font
- `ipython` (optional, for the Python REPL)
