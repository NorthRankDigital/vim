return {
  -- Telescope
  {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.8',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = {
      { '<leader>pf', function() require('telescope.builtin').find_files() end },
      { '<C-p>',      function() require('telescope.builtin').git_files() end },
      { '<leader>ps', function()
        require('telescope.builtin').grep_string({ search = vim.fn.input("Grep > ") })
      end },
    },
  },

  -- Color scheme
  {
    'ellisonleao/gruvbox.nvim',
    lazy = false,
    priority = 1000,
    config = function()
      require("gruvbox").setup({
        contrast = "dark", -- "hard", "soft", or "" (medium)
      })
      vim.cmd.colorscheme("gruvbox")
    end,
  },

  -- File explorer
  {
    'nvim-tree/nvim-tree.lua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
      require("nvim-tree").setup({
        notify = {
          threshold = vim.log.levels.ERROR,
        },
        sort = { sorter = "case_sensitive" },
        view = { width = 30, relativenumber = true },
        renderer = { group_empty = false },
        git = { ignore = false },
        filters = { dotfiles = false },
      })
    end,
  },

  -- Treesitter
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'master',
    build = ':TSUpdate',
    main = 'nvim-treesitter.configs',
    opts = {
      ensure_installed = {
        "javascript", "typescript", "tsx", "c", "lua", "vim", "vimdoc", "query",
        "markdown", "markdown_inline", "astro", "css", "html", "python", "php", "json",
      },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    },
  },

  -- Undotree
  {
    'mbbill/undotree',
    keys = { { '<leader>u', vim.cmd.UndotreeToggle } },
  },

  -- Git
  {
    'tpope/vim-fugitive',
    cmd = 'Git',
    keys = { { '<leader>gs', vim.cmd.Git } },
  },

  -- Mason (LSP server installer)
  {
    'williamboman/mason.nvim',
    config = function()
      require('mason').setup()
    end,
  },
  {
    'williamboman/mason-lspconfig.nvim',
    dependencies = { 'williamboman/mason.nvim', 'neovim/nvim-lspconfig' },
    config = function()
      require('mason-lspconfig').setup({
        ensure_installed = {
          'ts_ls',
          'eslint',
          'cssls',
          'html',
          'emmet_ls',
          'astro',
          'tailwindcss',
          'pyright',
          'intelephense',
          'lua_ls',
          'jsonls',
          'marksman',
        },
        automatic_installation = true,
        automatic_enable = { exclude = { 'astro' } },
      })
    end,
  },

  -- LSP
  {
    'neovim/nvim-lspconfig',
    dependencies = { 'williamboman/mason-lspconfig.nvim' },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        desc = 'LSP actions',
        callback = function(event)
          local opts = { buffer = event.buf }
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
          vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
          vim.keymap.set('n', 'go', vim.lsp.buf.type_definition, opts)
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
          vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)
          vim.keymap.set('n', '<leader>vn', vim.lsp.buf.rename, opts)
          vim.keymap.set('n', '<leader>va', vim.lsp.buf.code_action, opts)
          vim.keymap.set({ 'n', 'x' }, '<F3>', function()
            vim.lsp.buf.format({ async = true })
          end, opts)
        end,
      })

      vim.lsp.config('astro', {
        before_init = function(_, config)
          local dir = config.root_dir
          while dir do
            local tsdk = vim.fs.joinpath(dir, 'node_modules', 'typescript', 'lib')
            if vim.uv.fs_stat(vim.fs.joinpath(tsdk, 'tsserverlibrary.js')) then
              config.init_options = config.init_options or {}
              config.init_options.typescript = { tsdk = tsdk }
              return
            end
            local parent = vim.fs.dirname(dir)
            if parent == dir then return end -- hit filesystem root
            dir = parent
          end
        end,
      })

      -- Enable LSP servers
      vim.lsp.enable('ts_ls')
      vim.lsp.enable('eslint')
      vim.lsp.enable('cssls')
      vim.lsp.enable('html')
      vim.lsp.enable('emmet_ls')
      vim.lsp.enable('astro')
      vim.lsp.enable('tailwindcss')
      vim.lsp.enable('pyright')
      vim.lsp.enable('intelephense')
      vim.lsp.enable('lua_ls')
      vim.lsp.enable('jsonls')
      vim.lsp.enable('marksman')
    end,
  },

  -- Completion
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-nvim-lsp',
      'L3MON4D3/LuaSnip',
    },
    config = function()
      local cmp = require('cmp')
      local types = require('cmp.types')

      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
          ['<C-e>'] = cmp.mapping.close(),
        }),
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body)
          end,
        },
        sources = cmp.config.sources({
          {
            name = 'nvim_lsp',
            entry_filter = function(entry)
              return entry:get_kind() ~= types.lsp.CompletionItemKind.Snippet
            end,
          },
          { name = 'buffer' },
        }),
        preselect = cmp.PreselectMode.None,
        completion = {
          completeopt = 'menu,menuone,noinsert,noselect',
        },
        view = {
          entries = { name = 'custom', selection_order = 'near-cursor' },
        },
      })

      -- SCSS/SASS: disable completion on $
      for _, ft in ipairs({ 'scss', 'sass' }) do
        cmp.setup.filetype(ft, {
          enabled = function()
            local line = vim.api.nvim_get_current_line()
            local col = vim.api.nvim_win_get_cursor(0)[2]
            if line:sub(col, col) == '$' or line:sub(col - 1, col - 1) == '$' then
              return false
            end
            return true
          end,
          sources = cmp.config.sources({
            { name = 'nvim_lsp' },
            { name = 'buffer' },
          }),
        })
      end
    end,
  },
}
