-- Leader : doit être défini AVANT le chargement des plugins
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ----------------------------------------------------------------- options --
local o = vim.o

o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.wrap = false

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4

o.ignorecase = true
o.smartcase = true
o.inccommand = "split" -- aperçu live des :s///

o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400

o.splitright = true
o.splitbelow = true
o.mouse = "a"
o.clipboard = "" -- pas de X11 utile sur un noeud de calcul

-- Passer à false si le terminal ne gère pas le 24 bits (test awk du dégradé)
o.termguicolors = true

o.list = true
vim.opt.listchars = { tab = "> ", trail = "~", nbsp = "+" }

-- Navigation native : filet de sécurité si telescope casse un jour
o.path = vim.o.path .. ",**"
o.wildmenu = true
o.wildmode = "longest:full,full"

-- ----------------------------------------------------------------- keymaps --
local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Sauvegarder" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quitter" })

map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Sortir du mode terminal" })

map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Descendre la selection" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Monter la selection" })

map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Diagnostic precedent" })
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Diagnostic suivant" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Diagnostic sous le curseur" })

-- --------------------------------------------------------------- lazy.nvim --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local out = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({ { "Echec du clonage de lazy.nvim :\n", "ErrorMsg" }, { out, "WarningMsg" } }, true, {})
		return
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

	-- Theme ------------------------------------------------------------------
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			vim.cmd.colorscheme("tokyonight-night")
		end,
	},

	-- Barre de statut (icons_enabled = false : pas besoin de Nerd Font) -------
	{
		"nvim-lualine/lualine.nvim",
		opts = { options = { icons_enabled = false, theme = "tokyonight" } },
	},

	-- Recherche floue --------------------------------------------------------
	{
		"nvim-telescope/telescope.nvim",
		branch = "0.1.x",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
		keys = {
			{ "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Fichiers" },
			{ "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Grep (requiert ripgrep)" },
			{ "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Buffers" },
			{ "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Aide" },
			{ "<leader>fd", "<cmd>Telescope diagnostics<CR>", desc = "Diagnostics" },
		},
	},

	-- Git --------------------------------------------------------------------
	{ "lewis6991/gitsigns.nvim", opts = {} },

	-- Explorateur de fichiers editable comme un buffer -----------------------
	{
		"stevearc/oil.nvim",
		opts = { view_options = { show_hidden = true } },
		keys = { { "-", "<cmd>Oil<CR>", desc = "Explorateur de fichiers" } },
	},

	-- Petits utilitaires, Lua pur, zero dependance ---------------------------
	{ "echasnovski/mini.pairs", opts = {} },
	{ "echasnovski/mini.surround", opts = {} },
	{ "echasnovski/mini.comment", opts = {} },

	-- Treesitter : desactive automatiquement si gcc est absent ---------------
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "master",
		build = ":TSUpdate",
		enabled = vim.fn.executable("gcc") == 1,
		config = function()
			require("nvim-treesitter.configs").setup({
				ensure_installed = {
					"python",
					"lua",
					"c",
					"cpp",
					"fortran",
					"bash",
					"json",
					"yaml",
					"toml",
					"markdown",
				},
				highlight = { enable = true },
				indent = { enable = true },
			})
		end,
	},
}, {
	-- Pas d'appel reseau au demarrage : indispensable si le proxy tombe
	checker = { enabled = false },
	change_detection = { notify = false },
})

-- --------------------------------------------------- LSP (API native 0.11+) --
vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { border = "rounded", source = true },
})

vim.lsp.config("pylsp", {
	cmd = { "pylsp" },
	filetypes = { "python" },
	root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
})

vim.lsp.config("ruff", {
	cmd = { "ruff", "server" },
	filetypes = { "python" },
	root_markers = { "pyproject.toml", "ruff.toml", ".git" },
})

-- N'active que les serveurs effectivement installes : aucune erreur au
-- demarrage si pylsp ou ruff manquent.
for name, exe in pairs({ pylsp = "pylsp", ruff = "ruff" }) do
	if vim.fn.executable(exe) == 1 then
		vim.lsp.enable(name)
	end
end

-- Autocompletion native, sans nvim-cmp ni blink
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
		end
	end,
})
