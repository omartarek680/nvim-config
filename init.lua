-- ========================================
-- BASIC SETTINGS
-- ========================================
vim.g.mapleader = " "          -- spacebar is the "leader" key for shortcuts
vim.opt.number = true          -- show line numbers
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true       -- Tab key inserts spaces, not a tab character
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.hidden = true          -- switch files without saving first
vim.opt.updatetime = 300       -- faster response for autocomplete/git signs
vim.opt.signcolumn = "yes"     -- reserve space for error/git markers
vim.opt.termguicolors = true   -- better colors
vim.opt.splitbelow = true      -- horizontal splits (:split) open BELOW instead of above
vim.opt.splitright = true      -- vertical splits (:vsplit) open to the RIGHT instead of left

-- Run current Python file with F5
vim.keymap.set("n", "<F5>", ":!clear && python3 %<CR>")

-- ========================================
-- DJANGO SHORTCUTS
-- ========================================
-- These open a terminal split at the bottom and run the command.
-- Uses "manage.py" from wherever Neovim's current directory is,
-- so make sure you opened Neovim from your project root (where manage.py lives).

vim.keymap.set("n", "<leader>mm", ":split | terminal python manage.py makemigrations<CR>i")
vim.keymap.set("n", "<leader>mg", ":split | terminal python manage.py migrate<CR>i")
vim.keymap.set("n", "<leader>rs", ":split | terminal python manage.py runserver<CR>i")
vim.keymap.set("n", "<leader>sh", ":split | terminal python manage.py shell<CR>i")

-- ========================================
-- SAVE SHORTCUTS
-- ========================================
vim.keymap.set("n", "<leader>w", ":w<CR>")     -- save current file
vim.keymap.set("n", "<leader>wa", ":wa<CR>")   -- save ALL open files
vim.keymap.set("n", "<C-s>", ":w<CR>")         -- Ctrl+S also saves (like most editors)
vim.keymap.set("i", "<C-s>", "<Esc>:w<CR>a")   -- Ctrl+S works even while typing (insert mode)

-- ========================================
-- PLUGIN MANAGER (lazy.nvim) — auto-installs itself
-- ========================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ========================================
-- PLUGINS
-- ========================================
require("lazy").setup({

  -- Colorscheme (kept tokyonight, tuned for richer contrast)
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    opts = {
      style = "storm",              -- "storm" / "moon" give more contrast than default "night"
      styles = {
        comments = { italic = true },
        keywords = { italic = true },
        functions = {},
        variables = {},
      },
    },
  },

  -- Optional second colorscheme with very distinct per-token colors.
  -- Not activated by default — see bottom of file to switch to it.
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },

  -- File explorer
  { "nvim-tree/nvim-tree.lua", dependencies = { "nvim-tree/nvim-web-devicons" } },

  -- Fuzzy finder (files, text search)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- Status line
  { "nvim-lualine/lualine.nvim" },

  -- Git signs in the left margin
  { "lewis6991/gitsigns.nvim" },

  -- Auto-close brackets/quotes
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

  -- Rainbow-colored nested brackets/tags, makes deep nesting easy to scan
  {
    "hiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("rainbow-delimiters.setup").setup({})
    end,
  },

  -- Comment toggling (gcc to comment a line)
  { "numToStr/Comment.nvim", opts = {} },

  -- VS Code-style terminal panel (toggle open/close, stays at the bottom)
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {
      size = 15,                  -- height of the terminal panel
      open_mapping = [[<C-`>]],   -- Ctrl+` toggles it, same as VS Code
      direction = "horizontal",   -- opens at the bottom
      shade_terminals = true,
      start_in_insert = true,
      persist_size = true,
      close_on_exit = true,
    },
  },

  -- Syntax highlighting (understands Python, Dockerfiles, etc.)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
  },

  -- LSP + autocomplete + linting stack
  { "neovim/nvim-lspconfig" },
  { "williamboman/mason.nvim" },              -- installs language servers for you
  { "williamboman/mason-lspconfig.nvim" },
  { "hrsh7th/nvim-cmp" },                     -- autocomplete engine
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  { "L3MON4D3/LuaSnip" },                     -- snippets
  { "saadparwaiz1/cmp_luasnip" },

  -- Auto-install non-LSP formatters/linters via Mason
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "dockerfile-language-server", -- Dockerfile LSP
          "docker-compose-language-service", -- Docker Compose LSP
        },
        auto_update = false,
        run_on_start = true,
      })
    end,
  },

  -- Unified formatting
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        python = { "ruff_format" },
        dockerfile = { "dockerfile" },
      },
      format_on_save = {
        timeout_ms = 1000,
        lsp_fallback = true,
      },
    },
  },

})

-- ========================================
-- COLORSCHEME
-- ========================================
-- Default: tokyonight (storm style, set above for richer contrast).
-- To try catppuccin instead, comment the line below and uncomment the next one.
vim.cmd.colorscheme("tokyonight")
-- vim.cmd.colorscheme("catppuccin-mocha")

-- ========================================
-- FILE EXPLORER + FUZZY FINDER KEYMAPS
-- ========================================
require("nvim-tree").setup({
  on_attach = function(bufnr)
    local api = require("nvim-tree.api")
    local opts = { buffer = bufnr, noremap = true, silent = true, nowait = true }

    -- Load all the default keymaps first (Enter to open, a/d/r to create/delete/rename, etc.)
    api.config.mappings.default_on_attach(bufnr)

    -- Then add/override these specific ones:
    vim.keymap.set("n", "v", api.node.open.vertical, opts)     -- open file in vertical split
    vim.keymap.set("n", "s", api.node.open.horizontal, opts)   -- open file in horizontal split
  end,
})
vim.keymap.set("n", "<C-n>", ":NvimTreeToggle<CR>")

require("telescope").setup()
local builtin = require("telescope.builtin")
vim.keymap.set("n", "<C-p>", builtin.find_files)      -- Ctrl+P: search files
vim.keymap.set("n", "<leader>g", builtin.live_grep)    -- Space+g: search text in files

require("lualine").setup({
  options = {
    icons_enabled = false,       -- no small icons, just text
    theme = "tokyonight",
    component_separators = "|",
    section_separators = "",
  },
  sections = {
    lualine_a = { "mode" },              -- NORMAL / INSERT / VISUAL
    lualine_b = { "branch" },            -- current git branch
    lualine_c = { "filename" },          -- open file name
    lualine_x = { "filetype" },          -- e.g. python
    lualine_y = { "progress" },          -- % through file
    lualine_z = { "location" },          -- line:column
  },
})
require("gitsigns").setup()

-- ========================================
-- TREESITTER (better syntax highlighting)
-- ========================================
-- Wrapped in pcall: if treesitter fails to load, it won't block
-- everything below it (Mason, LSP, autocomplete) from running.
local ts_ok, ts_configs = pcall(require, "nvim-treesitter.configs")
if ts_ok then
  ts_configs.setup({
    ensure_installed = {
      "python", "lua", "yaml", "dockerfile"
    },
    highlight = {
      enable = true,
      additional_vim_regex_highlighting = false,  -- avoid double-highlighting conflicts
    },
    indent = { enable = true },
  })
else
  vim.notify("nvim-treesitter.configs failed to load — run :TSUpdate then restart Neovim", vim.log.levels.WARN)
end

-- ========================================
-- PIPENV / VIRTUALENV AUTO-DETECTION
-- ========================================
-- If this project uses Pipenv, point Neovim's Python at the Pipenv venv
-- so autocomplete knows about your installed packages (Django, DRF, etc.)
local function get_pipenv_python()
  if vim.fn.filereadable("Pipfile") == 1 then
    local venv = vim.fn.trim(vim.fn.system("pipenv --venv"))
    if vim.v.shell_error == 0 then
      return venv .. "/bin/python"
    end
  end
  return nil
end
local pipenv_python = get_pipenv_python()

-- ========================================
-- MASON (installs the language servers automatically)
-- ========================================
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "pyright", "ruff", "dockerls", "docker_compose_language_service" },
})

-- ========================================
-- AUTOCOMPLETE ENGINE SETUP
-- ========================================
local cmp = require("cmp")
cmp.setup({
  snippet = {
    expand = function(args)
      require("luasnip").lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }), -- Enter accepts suggestion
    ["<C-Space>"] = cmp.mapping.complete(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  }),
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- ========================================
-- PYRIGHT — completions & navigation, TYPE CHECKING OFF
-- ========================================
vim.lsp.config("pyright", {
  capabilities = capabilities,
  before_init = function(_, config)
    if pipenv_python then
      config.settings.python = config.settings.python or {}
      config.settings.python.pythonPath = pipenv_python
    end
  end,
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "off",     -- <-- this is what disables type checking
        diagnosticMode = "off",
        useLibraryCodeForTypes = true,
      },
    },
  },
})
vim.lsp.enable("pyright")

-- ========================================
-- RUFF — linting and formatting only (fast, no type checking)
-- ========================================
vim.lsp.config("ruff", {
  capabilities = capabilities,
  init_options = {
    settings = {
      lint = { enable = true },
    },
  },
})
vim.lsp.enable("ruff")

-- ========================================
-- DOCKERFILE LSP
-- ========================================
vim.lsp.config("dockerls", {
  capabilities = capabilities,
})
vim.lsp.enable("dockerls")

-- ========================================
-- DOCKER COMPOSE LSP
-- ========================================
vim.lsp.config("docker_compose_language_service", {
  capabilities = capabilities,
})
vim.lsp.enable("docker_compose_language_service")

-- ========================================
-- LSP KEYMAPS (go to definition, find references, etc.)
-- ========================================
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)      -- go to definition
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)      -- find references
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)            -- show docs/hover info
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)  -- rename symbol
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- code action (quick fix)
  end,
})
