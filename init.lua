vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.wrap = false
vim.o.cursorcolumn = false
vim.o.shiftwidth = 2
vim.opt.scrolloff = 8
vim.o.smartindent = true
vim.o.ignorecase = true
vim.o.tabstop = 2
vim.o.swapfile = false
vim.o.undofile = true
vim.o.winborder = "rounded"
vim.opt.guicursor = "n-v-c-i:block"
vim.g.mapleader = " "

vim.keymap.set('i', 'jj', '<Esc>')
vim.keymap.set('n', '<leader>o', ':update<CR> :source<CR>')
vim.keymap.set('n', '<leader>w', ':write<CR>')
vim.keymap.set('n', '<leader>q', ':quit<CR>')
vim.keymap.set({ 'n', 'v', 'x' }, '<leader>y', '"+y')
vim.keymap.set({ 'n', 'v', 'x' }, '<leader>d', '"+d')
vim.keymap.set({ 'n', 'v', 'x' }, '<leader>s', ':e #<CR>')
vim.keymap.set({ 'n', 'v', 'x' }, '<leader>S', ':sf #<CR>')

vim.pack.add({
	{ src = 'https://github.com/kdheepak/monochrome.nvim' },
	{ src = 'https://github.com/stevearc/oil.nvim' },
	{ src = 'https://github.com/echasnovski/mini.pick' },
	{ src = 'https://github.com/echasnovski/mini.extra' },
	{ src = 'https://github.com/nvim-mini/mini.completion' },
	{ src = 'https://github.com/nvim-mini/mini.pairs' },
	{ src = 'https://github.com/nvim-mini/mini.keymap' },
	{ src = 'https://github.com/mason-org/mason.nvim' },
	{ src = 'https://github.com/neovim/nvim-lspconfig' },
	{ src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
	{ src = 'https://github.com/folke/zen-mode.nvim' },
	{ src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
	{ src = 'https://github.com/folke/tokyonight.nvim' },
	{ src = 'https://github.com/rose-pine/neovim', name = 'rose-pine' },
	{ src = 'https://github.com/rebelot/kanagawa.nvim' },
	{ src = 'https://github.com/ellisonleao/gruvbox.nvim' },
	{ src = 'https://github.com/EdenEast/nightfox.nvim' },
	{ src = 'https://github.com/neanias/everforest-nvim' },
	{ src = 'https://github.com/Mofiqul/dracula.nvim' },
})

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(ev)
		local opts = { buffer = ev.buf }
		vim.keymap.set('n', 'grd', vim.lsp.buf.definition, opts)
		vim.keymap.set('n', 'grD', vim.lsp.buf.declaration, opts)
		vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
		vim.keymap.set('n', '<leader>ld', vim.diagnostic.open_float, opts)
		vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end, opts)
		vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end, opts)
	end,
})

vim.o.completeopt = 'menuone,noselect,fuzzy'

require "mini.completion".setup()
require "mini.pairs".setup()
vim.lsp.config('*', { capabilities = MiniCompletion.get_lsp_capabilities() })

local map_multistep = require "mini.keymap".map_multistep
map_multistep('i', '<Tab>', { 'pmenu_next' })
map_multistep('i', '<S-Tab>', { 'pmenu_prev' })
map_multistep('i', '<CR>', { 'pmenu_accept', 'minipairs_cr' })
map_multistep('i', '<BS>', { 'minipairs_bs' })

require "nvim-treesitter".setup()

local ts_langs = {
	'c', 'cpp', 'lua', 'vim', 'vimdoc', 'query', 'bash', 'php',
	'python', 'json', 'html', 'css', 'markdown', 'markdown_inline',
}
local ts_missing = vim.tbl_filter(function(lang)
	return #vim.api.nvim_get_runtime_file('parser/' .. lang .. '.*', false) == 0
end, ts_langs)
if #ts_missing > 0 and vim.fn.executable('tree-sitter') == 1 then
	require "nvim-treesitter".install(ts_missing)
end

vim.api.nvim_create_autocmd('FileType', {
	callback = function(ev)
		pcall(vim.treesitter.start, ev.buf)
	end,
})

require "mini.pick".setup()
require "mini.extra".setup()
require "oil".setup()
require "mason".setup()
require "zen-mode".setup()

vim.keymap.set('n', '<leader>f', ":Pick files<CR>")
vim.keymap.set('n', '<leader>h', ":Pick help<CR>")
vim.keymap.set('n', '<leader>e', ":Oil<CR>")
vim.keymap.set('n', '<leader>lf', vim.lsp.buf.format)

vim.keymap.set({ 'n', 'v' }, "<leader>zz", function()
	require("zen-mode").setup {
		window = {
			width = 90,
			options = {}
		},
	}
	require("zen-mode").toggle()
	vim.wo.wrap = false
	vim.wo.number = true
	vim.wo.rnu = true
end)

vim.lsp.enable("lua_ls")
vim.lsp.enable("intelephense")
vim.lsp.enable("clangd")

local themes = {
	'matugen',
	'monochrome',
	'catppuccin-mocha', 'catppuccin-macchiato', 'catppuccin-frappe', 'catppuccin-latte',
	'tokyonight-night', 'tokyonight-storm', 'tokyonight-moon', 'tokyonight-day',
	'rose-pine-main', 'rose-pine-moon', 'rose-pine-dawn',
	'kanagawa-wave', 'kanagawa-dragon', 'kanagawa-lotus',
	'gruvbox',
	'nightfox', 'carbonfox', 'nordfox', 'terafox', 'duskfox', 'dawnfox',
	'everforest',
	'dracula', 'dracula-soft',
	'habamax', 'retrobox', 'sorbet', 'unokai',
}
local theme_file = vim.fn.stdpath('state') .. '/colorscheme'

vim.api.nvim_create_autocmd('ColorScheme', {
	callback = function(ev)
		vim.cmd('hi statusline guibg=NONE')
		vim.cmd('hi statuslinenc guibg=NONE')
		if not vim.g.theme_previewing then
			vim.fn.writefile({ ev.match }, theme_file)
		end
	end,
})

vim.keymap.set('n', '<leader>t', function()
	vim.g.theme_previewing = true
	MiniExtra.pickers.colorschemes({ names = themes }, {
		source = {
			name = 'Temi',
			choose = function(item)
				vim.g.theme_previewing = false
				vim.schedule(function() vim.cmd.colorscheme(item) end)
			end,
		},
	})
	vim.g.theme_previewing = false
end)

local saved = vim.fn.filereadable(theme_file) == 1 and vim.fn.readfile(theme_file)[1] or 'monochrome'
if not pcall(vim.cmd.colorscheme, saved) then
	vim.cmd.colorscheme('monochrome')
end

local matugen_dir = vim.fn.expand('~/.local/state/quickshell/user/generated')
local matugen_watch = vim.uv.new_fs_event()
local matugen_timer = vim.uv.new_timer()
if matugen_watch and matugen_timer and vim.uv.fs_stat(matugen_dir) then
	matugen_watch:start(matugen_dir, {}, function(_, filename)
		if filename ~= 'colors.json' then return end
		matugen_timer:start(200, 0, vim.schedule_wrap(function()
			if vim.g.colors_name == 'matugen' then
				vim.cmd.colorscheme('matugen')
			end
		end))
	end)
end

vim.diagnostic.config({
	virtual_text = true,
	signs = true,
	underline = true,
	severity_sort = true,
})

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>')
