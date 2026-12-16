-- Passer à false tant qu'aucune Nerd Font n'est installée côté terminal :
-- évite les carrés vides à la place des icônes.
local NERD_FONT = true

-- ----------------------------------------------------------------- leader --
-- Avant tout chargement de plugin. Mêmes touches que la config du Mac.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- ----------------------------------------------------------------- options --
local opt = vim.opt

opt.updatetime = 300
opt.undofile = true
opt.mouse = "a"
opt.confirm = true
opt.swapfile = false

-- Neovim >= 0.10 bascule automatiquement sur OSC 52 quand SSH_TTY est défini
-- et qu'aucun outil de presse-papier local n'existe : le yank remonte alors
-- dans le presse-papier Windows à travers le terminal. Dépend du support OSC 52
-- du terminal ; si ça ne marche pas, commenter cette ligne.
opt.clipboard = "unnamedplus"

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.termguicolors = true -- false si le terminal ne fait pas 24 bits
vim.o.winborder = "rounded"

opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.smartindent = true
opt.autoindent = true

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

opt.splitright = true
opt.splitbelow = true

opt.wrap = false
opt.textwidth = 0
opt.sidescroll = 1
opt.scrolloff = 5
opt.sidescrolloff = 8
opt.conceallevel = 2
opt.concealcursor = "nc"

opt.list = true
opt.listchars = { tab = "» ", trail = "·", extends = "▸", precedes = "◂", nbsp = "␣" }

-- Forme du curseur : bloc en normal/visuel, barre fine en insertion, souligné
-- en remplacement. Nécessite que le terminal gère DECSCUSR — MobaXterm le fait
-- sur les versions récentes, sinon la ligne est simplement sans effet.
opt.guicursor = table.concat({
	"n-v-c:block",
	"i-ci-ve:ver25",
	"r-cr:hor20",
	"o:hor50",
	"a:blinkwait700-blinkoff400-blinkon250",
}, ",")

-- Beaucoup de terminaux gardent la dernière forme envoyée après la sortie de
-- nvim : on restaure une barre fine pour ne pas laisser un bloc dans le shell.
vim.api.nvim_create_autocmd("VimLeave", {
	group = vim.api.nvim_create_augroup("restore_cursor", { clear = true }),
	callback = function()
		vim.o.guicursor = "a:ver25-blinkon250"
	end,
})

-- Filet de sécurité : navigation native si le picker casse un jour.
opt.path:append("**")
opt.wildmenu = true
opt.wildmode = "longest:full,full"

-- --------------------------------------------------------------- keymaps ---
local map = vim.keymap.set

map("n", "<C-d>", "<C-d>zz", { desc = "Scroll Down & Center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll Up & Center" })
map("n", "U", "<C-r>", { desc = "Redo" })

-- j/k suivent les lignes écran, sauf avec un compte (5j reste 5 lignes réelles)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

map({ "i", "n", "s" }, "<Esc>", function()
	vim.cmd("noh")
	return "<Esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })

-- n avance toujours, N recule toujours, quel que soit le sens du dernier / ou ?
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- Buffers : équivalents natifs de tes raccourcis bufferline
map("n", "<leader>bb", "<cmd>enew<CR>", { desc = "New buffer" })
map("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bp", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bx", "<cmd>bp|sp|bn|bd!<CR>", { desc = "Close current buffer" })

-- Terminal natif à la place de toggleterm
map("n", "<leader>tt", "<cmd>botright 15split | terminal<CR>", { desc = "Terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Sortir du mode terminal" })

-- Échap sur la home row, sans rien remapper côté système. Complément de
-- Caps Lock -> Ctrl gauche (PowerToys) : Ctrl vient du clavier, Échap de nvim.
-- `Ctrl-[` reste disponible partout, et fonctionne même hors de nvim.
map("i", "jk", "<Esc>")
map("i", "kj", "<Esc>")

-- Diagnostics
map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Diagnostic précédent" })
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Diagnostic suivant" })
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Diagnostic sous le curseur" })
map("n", "<leader>xq", vim.diagnostic.setloclist, { desc = "Diagnostics -> loclist" })

-- Surbrillance du texte copié / collé
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
	group = vim.api.nvim_create_augroup("highlight_yank", { clear = true }),
	callback = function()
		if vim.hl and vim.hl.hl_op then
			vim.hl.hl_op()
		end
	end,
})

-- q ferme les buffers utilitaires
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("close_with_q", { clear = true }),
	pattern = { "help", "qf", "checkhealth", "lspinfo", "man", "startuptime", "notify" },
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		map("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true, desc = "Quit buffer" })
	end,
})

-- ------------------------------------------------------------- lazy.nvim ---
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
		vim.api.nvim_echo({
			{ "Échec du clonage de lazy.nvim :\n", "ErrorMsg" },
			{ out, "WarningMsg" },
		}, true, {})
		return
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

	-- Thème ------------------------------------------------------------------
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1000,
		config = function()
			require("catppuccin").setup({
				transparent_background = true,
				auto_integrations = true,
			})
			vim.cmd.colorscheme("catppuccin")
		end,
	},

	-- which-key --------------------------------------------------------------
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "helix",
			spec = {
				{
					mode = { "n", "x" },
					{ "<leader>b", group = "buffer" },
					{ "<leader>c", group = "code" },
					{ "<leader>f", group = "file/find" },
					{ "<leader>g", group = "git" },
					{ "<leader>gh", group = "hunks" },
					{ "<leader>l", group = "LSP" },
					{ "<leader>lg", group = "goto" },
					{ "<leader>m", group = "[M]-Surround" },
					{ "<leader>t", group = "terminal/toggle" },
					{ "<leader>x", group = "diagnostics/quickfix" },
					{ "[", group = "prev" },
					{ "]", group = "next" },
					{ "g", group = "goto" },
					{ "z", group = "fold" },
				},
			},
		},
	},

	-- Pickers, entrées, notifications --------------------------------------
	-- snacks remplace telescope : telescope 0.1.x s'appuie sur des API que
	-- Neovim a fait évoluer (ft_to_lang, make_position_params sans
	-- position_encoding) et casse en 0.13. snacks est maintenu au rythme de
	-- nvim, en Lua pur, sans dépendance binaire.
	--
	-- `grep` a besoin de ripgrep dans le PATH ; sans lui, seul le picker de
	-- fichiers fonctionne.
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		---@type snacks.Config
		opts = {
			-- Désactive treesitter/LSP au-dessus d'un seuil de taille. Utile
			-- ici : les logs de calcul et les fichiers de maillage sont gros.
			bigfile = { enabled = true },
			-- Remplace vim.ui.input par une fenêtre flottante.
			input = { enabled = true },
			notifier = { enabled = true },
			-- ui_select pose vim.ui.select : les menus de code action passent
			-- par le picker au lieu de la ligne de commande.
			picker = { enabled = true, ui_select = true },
		},
		keys = {
			{
				"<leader>ff",
				function()
					Snacks.picker.files()
				end,
				desc = "Fichiers",
			},
			{
				"<leader>fg",
				function()
					Snacks.picker.grep()
				end,
				desc = "Grep (ripgrep)",
			},
			{
				"<leader>fb",
				function()
					Snacks.picker.buffers()
				end,
				desc = "Buffers",
			},
			{
				"<leader>fh",
				function()
					Snacks.picker.help()
				end,
				desc = "Aide",
			},
			{
				"<leader>fk",
				function()
					Snacks.picker.keymaps()
				end,
				desc = "Keymaps",
			},
			{
				"<leader>fo",
				function()
					Snacks.picker.recent()
				end,
				desc = "Fichiers récents",
			},
			{
				"<leader>fw",
				function()
					Snacks.picker.grep_word()
				end,
				desc = "Grep du mot sous le curseur",
				mode = { "n", "x" },
			},
			{
				"<leader>f/",
				function()
					Snacks.picker.lines()
				end,
				desc = "Recherche dans le buffer",
			},
			{
				"<leader>fr",
				function()
					Snacks.picker.resume()
				end,
				desc = "Rouvrir le dernier picker",
			},
			{
				"<leader>fn",
				function()
					Snacks.picker.notifications()
				end,
				desc = "Historique des notifications",
			},
			{
				"<leader>xx",
				function()
					Snacks.picker.diagnostics()
				end,
				desc = "Diagnostics (projet)",
			},
		},
	},

	-- Complétion -------------------------------------------------------------
	{
		"saghen/blink.cmp",
		version = "1.*",
		event = "InsertEnter",
		opts = {
			-- CRUCIAL ici : le matcher Rust de blink est un binaire précompilé
			-- lié à une glibc récente, il ne démarrerait pas sur glibc 2.28.
			-- L'implémentation Lua est plus lente mais sans dépendance binaire.
			fuzzy = { implementation = "lua" },
			signature = { enabled = true },
			sources = { default = { "lsp", "path", "snippets" } },
			completion = {
				menu = { border = "rounded" },
				documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
			},
		},
	},

	-- Treesitter (branche main : master est gelée et ne gère pas 0.12+) -------
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		-- La branche main délègue la compilation des parsers au CLI tree-sitter.
		-- Sans lui (ou sans compilateur C), le plugin est simplement ignoré.
		enabled = vim.fn.executable("gcc") == 1 and vim.fn.executable("tree-sitter") == 1,
		build = function()
			require("nvim-treesitter").update()
		end,
		config = function()
			local ts = require("nvim-treesitter")
			ts.install({
				"lua",
				"vim",
				"vimdoc",
				"python",
				"bash",
				"c",
				"cpp",
				"fortran",
				"json",
				"yaml",
				"toml",
				"markdown",
				"markdown_inline",
			})

			-- Sur `main`, le plugin n'installe que parsers et queries : la
			-- coloration et l'indentation se câblent à la main.
			local available
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("treesitter-attach", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang then
						return
					end

					local function attach(buf)
						if vim.treesitter.query.get(lang, "highlights") then
							vim.treesitter.start(buf, lang)
						end
						if vim.treesitter.query.get(lang, "indents") then
							vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
						end
					end

					if vim.treesitter.language.add(lang) then
						return attach(args.buf)
					end
					-- Équivalent de l'ancien auto_install
					available = available or ts.get_available()
					if vim.list_contains(available, lang) then
						ts.install(lang):await(vim.schedule_wrap(function(_, ok)
							if ok and vim.api.nvim_buf_is_valid(args.buf) then
								attach(args.buf)
							end
						end))
					end
				end,
			})
		end,
	},

	-- Navigation -------------------------------------------------------------
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"s",
				mode = { "n", "x", "o" },
				function()
					require("flash").jump()
				end,
				desc = "Flash",
			},
			{
				"S",
				mode = { "n", "x", "o" },
				function()
					require("flash").treesitter()
				end,
				desc = "Flash Treesitter",
			},
			{
				"r",
				mode = "o",
				function()
					require("flash").remote()
				end,
				desc = "Remote Flash",
			},
			{
				"<c-s>",
				mode = "c",
				function()
					require("flash").toggle()
				end,
				desc = "Toggle Flash Search",
			},
		},
	},

	-- Navigation unifiée nvim <-> tmux : <C-h/j/k/l> franchissent la frontière
	-- entre fenêtres nvim et panneaux tmux, sans avoir à sortir par le préfixe.
	-- Nécessite les bindings miroir dans ~/.tmux.conf, sinon seule la moitié
	-- nvim répond. Ne PAS remapper <C-h/j/k/l> ailleurs dans ce fichier.
	{
		"christoomey/vim-tmux-navigator",
		cmd = {
			"TmuxNavigateLeft",
			"TmuxNavigateDown",
			"TmuxNavigateUp",
			"TmuxNavigateRight",
			"TmuxNavigatePrevious",
		},
		keys = {
			{ "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
			{ "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
			{ "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
			{ "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
			{ "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
		},
	},

	{
		"stevearc/oil.nvim",
		lazy = false,
		dependencies = NERD_FONT and { { "nvim-mini/mini.icons", opts = {} } } or {},
		opts = { view_options = { show_hidden = true } },
		keys = { { "<leader>n", "<cmd>Oil --float<CR>", desc = "Ouvrir le dossier parent (Oil)" } },
	},

	-- Édition ----------------------------------------------------------------
	{ "nvim-mini/mini.pairs", version = false, opts = {} },
	{ "nvim-mini/mini.ai", version = false, event = "VeryLazy", opts = {} },
	{
		"nvim-mini/mini.surround",
		version = false,
		opts = {
			-- Remappé sur <leader>m comme sur le Mac, le préfixe gs par défaut
			-- n'est pas utilisé.
			mappings = {
				add = "<leader>ma",
				delete = "<leader>md",
				find = "<leader>mf",
				find_left = "<leader>mF",
				highlight = "<leader>mh",
				replace = "<leader>mr",
				update_n_lines = "<leader>mn",
			},
		},
	},
	{
		"nvim-mini/mini.move",
		version = false,
		opts = {
			mappings = {
				left = "<M-h>",
				right = "<M-l>",
				down = "<M-j>",
				up = "<M-k>",
				line_left = "<M-h>",
				line_right = "<M-l>",
				line_down = "<M-j>",
				line_up = "<M-k>",
			},
			options = { reindent_linewise = true },
		},
	},

	-- Git --------------------------------------------------------------------
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			on_attach = function(buf)
				local gs = require("gitsigns")
				local function m(l, r, d)
					map("n", l, r, { buffer = buf, desc = d })
				end
				m("]h", function()
					gs.nav_hunk("next")
				end, "Hunk suivant")
				m("[h", function()
					gs.nav_hunk("prev")
				end, "Hunk précédent")
				m("<leader>ghp", gs.preview_hunk, "Preview hunk")
				m("<leader>ghr", gs.reset_hunk, "Reset hunk")
				m("<leader>ghs", gs.stage_hunk, "Stage hunk")
				m("<leader>ghb", function()
					gs.blame_line({ full = true })
				end, "Blame line")
			end,
		},
	},

	-- Barre de statut --------------------------------------------------------
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		opts = {
			options = { theme = "auto", icons_enabled = NERD_FONT, globalstatus = true },
			sections = {
				lualine_x = {
					{
						function()
							return "  @" .. vim.fn.reg_recording()
						end,
						cond = function()
							return vim.fn.reg_recording() ~= ""
						end,
						color = { fg = "#f38ba8", gui = "bold" },
					},
					"encoding",
					"filetype",
				},
			},
		},
	},
}, {
	-- Aucun appel réseau au démarrage : indispensable si le proxy tombe.
	checker = { enabled = false },
	change_detection = { notify = false },
})

-- ===================================================== LSP (API native 0.11+)

-- L'environnement métier (script d'init CERES) exporte un PYTHONPATH et un
-- PYTHONHOME qui pointent vers la stdlib Python embarquée de MEDCoupling.
-- Tout outil Python lancé en héritant de ça charge une stdlib incohérente avec
-- son propre interpréteur et meurt au démarrage (ModuleNotFoundError sur
-- _posixsubprocess, msvcrt, importlib._abc selon les cas).
--
-- On lance donc les serveurs avec ces deux variables retirées, SANS toucher au
-- shell lui-même : `env -u VAR` n'affecte que le processus fils.
local function clean_py(cmd)
	return vim.list_extend({ "env", "-u", "PYTHONPATH", "-u", "PYTHONHOME" }, cmd)
end

-- ...mais le PYTHONPATH contient aussi les modules métier qu'on veut que
-- l'analyse statique résolve (le `from CERES import ...`). On le capture donc
-- au démarrage de nvim pour le repasser en chemins d'analyse. Conséquence :
-- lancer nvim APRÈS le script d'environnement CERES, sinon la liste est vide
-- et les imports métier apparaîtront comme non résolus.
local function py_extra_paths()
	local pp = vim.env.PYTHONPATH
	if not pp or pp == "" then
		return {}
	end
	return vim.split(pp, ":", { trimempty = true })
end

local PY_PATHS = py_extra_paths()

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { border = "rounded", source = true, header = "", prefix = "" },
	signs = NERD_FONT and {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = " ",
		},
	} or true,
})

-- Déclaration des serveurs. Aucun n'est activé ici : voir la boucle plus bas.
vim.lsp.config("basedpyright", {
	cmd = clean_py({ "basedpyright-langserver", "--stdio" }),
	filetypes = { "python" },
	root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
	settings = {
		-- basedpyright lit les deux espaces de noms ; on remplit les deux pour
		-- ne pas dépendre de celui qu'il privilégie selon la version.
		python = {
			analysis = { extraPaths = PY_PATHS },
		},
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard",
				diagnosticMode = "openFilesOnly",
				extraPaths = PY_PATHS,
			},
		},
	},
})

vim.lsp.config("pylsp", {
	cmd = clean_py({ "pylsp" }),
	filetypes = { "python" },
	root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
	settings = {
		pylsp = {
			plugins = {
				jedi = { extra_paths = PY_PATHS },
				-- ruff tient le lint et le formatage : on coupe les doublons
				-- intégrés à pylsp pour ne pas voir chaque erreur deux fois.
				pycodestyle = { enabled = false },
				pyflakes = { enabled = false },
				mccabe = { enabled = false },
			},
		},
	},
})

vim.lsp.config("ruff", {
	cmd = { "ruff", "server" },
	filetypes = { "python" },
	root_markers = { "pyproject.toml", "ruff.toml", ".git" },
})

vim.lsp.config("clangd", {
	cmd = { "clangd", "--background-index" },
	filetypes = { "c", "cpp" },
	root_markers = { "compile_commands.json", ".clangd", ".git" },
})

-- N'active que les serveurs réellement présents dans le PATH : rien à
-- commenter quand un binaire manque, et aucune erreur au démarrage.
local servers = {
	basedpyright = "basedpyright-langserver",
	pylsp = "pylsp",
	ruff = "ruff",
	clangd = "clangd",
}
-- basedpyright et pylsp font le même travail : si les deux sont installés on
-- ne garde que basedpyright, pour ne pas dupliquer les diagnostics.
if vim.fn.executable(servers.basedpyright) == 1 then
	servers.pylsp = nil
end
for name, exe in pairs(servers) do
	if vim.fn.executable(exe) == 1 then
		vim.lsp.enable(name)
	end
end

vim.lsp.inlay_hint.enable(true)

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local function m(keys, func, desc, mode)
			map(mode or "n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end

		-- Mêmes préfixes que sur le Mac : <leader>lg* pour la navigation.
		--
		-- Pickers snacks : liste filtrable avec aperçu, saut direct s'il n'y
		-- a qu'un résultat.
		m("<leader>lgd", function()
			Snacks.picker.lsp_definitions()
		end, "[G]oto [d]efinition")
		m("<leader>lgD", function()
			Snacks.picker.lsp_declarations()
		end, "[G]oto [D]eclaration")
		m("<leader>lgr", function()
			Snacks.picker.lsp_references()
		end, "[G]oto [R]eferences")
		m("<leader>lgi", function()
			Snacks.picker.lsp_implementations()
		end, "[G]oto [I]mplementation")
		m("<leader>lgt", function()
			Snacks.picker.lsp_type_definitions()
		end, "[G]oto [T]ype Definition")
		m("<leader>lgO", function()
			Snacks.picker.lsp_symbols()
		end, "[O]pen D[O]cument Symbols")
		m("<leader>lgW", function()
			Snacks.picker.lsp_workspace_symbols()
		end, "[O]pen [W]orkspace Symbols")

		m("K", vim.lsp.buf.hover, "Hover Documentation")
		-- gra / grn sont les keymaps natifs 0.11+ ; on double avec les <leader>
		-- de la config du Mac pour garder les deux réflexes.
		m("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction", { "n", "v" })
		m("<leader>cn", vim.lsp.buf.rename, "Re[n]ame")
		m("<leader>cf", function()
			vim.lsp.buf.format({ async = true })
		end, "[F]ormat Buffer")

		m("<leader>th", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
		end, "Toggle Inlay [H]ints")

		-- Complétion native désactivée : blink.cmp s'en charge.
	end,
})

-- Surcouche locale non versionnée (chemins ou réglages propres à la machine).
-- Créer ~/.config/nvim/lua/local.lua et l'ajouter au .gitignore.
pcall(require, "local")
