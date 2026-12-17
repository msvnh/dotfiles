-- Global Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.scrolloff = 999
vim.o.wrap = false
vim.o.signcolumn = 'yes'
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.expandtab = true
vim.o.swapfile = false
vim.o.winborder = "rounded"
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.completeopt = 'menuone,noselect,popup'
vim.g.have_nerd_font = true
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

-- General keymaps
vim.g.mapleader = " "
vim.keymap.set('n', '<leader>w', ':w<CR>', { desc = 'Write File' })
vim.keymap.set('n', '<leader>qq', ':quit<CR>', { desc = 'Quit' })
vim.keymap.set('n', '<leader>qw', ':wq<CR>', { desc = 'Write and Quit' })
vim.keymap.set('n', '<leader>q!', ':q!<CR>', { desc = 'Quit without saving' })
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to left buffer' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to right buffer' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to lower buffer' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to upper buffer' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
vim.keymap.set('n', '<Esc>', ':nohlsearch<CR>')

---- Packages & configurations

-- Packages
vim.pack.add({
    { src = "https://github.com/vague2k/vague.nvim" },
    { src = "https://github.com/sainnhe/gruvbox-material" },
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/nvim-mini/mini.pick" },
    { src = "https://github.com/nvim-mini/mini.animate" },
    { src = "https://github.com/nvim-mini/mini.icons" },
    { src = "https://github.com/nvim-mini/mini.ai" },
    { src = "https://github.com/nvim-mini/mini.surround" },
    { src = "https://github.com/nvim-mini/mini.statusline" },
    { src = "https://github.com/folke/which-key.nvim" },
    { src = "https://github.com/folke/todo-comments.nvim" },
    { src = "https://github.com/kdheepak/lazygit.vim" },
    { src = "https://github.com/sphamba/smear-cursor.nvim" },
})

-- Require initialisations
require('mini.icons').setup()
local minipick = require('mini.pick')
minipick.setup()
local animate = require('mini.animate')
animate.setup({
    cursor = { enable = false }, -- smear-cursor handles cursor animation
    scroll = {
        enable = true,
        timing = animate.gen_timing.linear({ duration = 100, unit = 'total' }),
    },
})
require('mini.ai').setup({
    mappings = {
        around_next = 'aa',
        inside_next = 'ii',
    },
    n_lines = 500,
})
require('mini.surround').setup()
local statusline = require('mini.statusline')
statusline.setup { use_icons = vim.g.have_nerd_font }
statusline.section_location = function() return '%2l:%2v' end
require('oil').setup({ columns = { 'icon' } })
require('todo-comments').setup()
require('smear_cursor').setup()
require('which-key').add({
    { '<leader>l', group = 'LSP' },
})

-- Gruvbox
vim.g.gruvbox_material_background = 'hard'
vim.g.gruvbox_material_foreground = 'mix'
vim.g.gruvbox_material_better_performance = 1
vim.cmd.colorscheme('gruvbox-material')

-- LSP
vim.lsp.enable({ 'lua_ls', 'clangd', 'pyright', 'ruff', 'gopls', 'zls' })
vim.diagnostic.config({ virtual_text = true })
vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local function map(lhs, rhs, desc, mode)
            vim.keymap.set(mode or 'n', lhs, rhs, { buffer = ev.buf, desc = 'LSP: ' .. desc })
        end

        -- Autocomplete (accept with <C-y>)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method('textDocument/completion') then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
        end

        -- Navigation
        map('<leader>ld', vim.lsp.buf.definition, 'Go to definition')
        map('<leader>lD', vim.lsp.buf.declaration, 'Go to declaration')
        map('<leader>li', vim.lsp.buf.implementation, 'Go to implementation')
        map('<leader>lt', vim.lsp.buf.type_definition, 'Go to type definition')
        map('<leader>lr', vim.lsp.buf.references, 'References')

        -- Info
        map('<leader>lh', vim.lsp.buf.hover, 'Hover docs')
        map('<leader>ls', vim.lsp.buf.signature_help, 'Signature help')
        map('<leader>lS', vim.lsp.buf.document_symbol, 'Document symbols')
        map('<leader>lW', vim.lsp.buf.workspace_symbol, 'Workspace symbols')

        -- Edit
        map('<leader>lR', vim.lsp.buf.rename, 'Rename')
        map('<leader>la', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
        map('<leader>lf', vim.lsp.buf.format, 'Format buffer')

        -- Diagnostics
        map('<leader>le', vim.diagnostic.open_float, 'Line diagnostics')
        map('<leader>lq', vim.diagnostic.setloclist, 'Diagnostics list')
        map('<leader>ln', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'Next diagnostic')
        map('<leader>lp', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'Previous diagnostic')

        -- Toggles / maintenance
        map('<leader>lH', function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
        end, 'Toggle inlay hints')
        map('<leader>lI', '<cmd>checkhealth vim.lsp<CR>', 'LSP info/health')
        map('<leader>lx', '<cmd>LspRestart<CR>', 'Restart LSP')
    end,
})

-- Custom function (claude) that checks and runs cfn-lint in required files
local ns = vim.api.nvim_create_namespace('cfn-lint')

local function cfn_lint(buf)
  -- Only lint files that look like CloudFormation templates
  local head = table.concat(vim.api.nvim_buf_get_lines(buf, 0, 50, false), '\n')
  if not (head:find('AWSTemplateFormatVersion', 1, true) or head:find('Resources:', 1, true)) then
    return
  end

  vim.system({ 'cfn-lint', '-f', 'parseable', vim.api.nvim_buf_get_name(buf) }, { text = true }, function(res)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then return end
      local diags = {}
      for line in (res.stdout or ''):gmatch('[^\n]+') do
        local l, c, el, ec, code, msg = line:match('^.-:(%d+):(%d+):(%d+):(%d+):(%S-):(.*)$')
        if l then
          table.insert(diags, {
            lnum = tonumber(l) - 1, col = tonumber(c) - 1,
            end_lnum = tonumber(el) - 1, end_col = tonumber(ec) - 1,
            severity = code:sub(1, 1) == 'E' and vim.diagnostic.severity.ERROR or vim.diagnostic.severity.WARN,
            source = 'cfn-lint', code = code, message = msg,
          })
        end
      end
      vim.diagnostic.set(ns, buf, diags)
    end)
  end)
end

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
  pattern = { '*.yaml', '*.yml', '*.template', '*.json' },
  callback = function(ev) cfn_lint(ev.buf) end,
})

-- mini.pick
vim.keymap.set('n', '<leader>f', ':Pick files<CR>', { desc = 'Find files' })
vim.keymap.set('n', '<leader> ', ':Pick buffers<CR>', { desc = 'Find buffers' })
vim.keymap.set('n', '<leader>h', ':Pick help<CR>', { desc = 'Help' })
vim.keymap.set('n', '<leader>sg', function() minipick.builtin.grep_live() end, { desc = 'Live grep' })

-- Oil
vim.keymap.set('n', '<leader>e', ':Oil<CR>', { desc = 'Open Oil' })

-- Lazygit
vim.keymap.set('n', '<leader>gg', ':LazyGit<CR>', { desc = 'Open Lazygit' })
