return {
	{ "catppuccin/nvim", lazy = true, name = "catppuccin" },
	{ "morhetz/gruvbox" },
	{ "rebelot/kanagawa.nvim" },
	{ "rose-pine/neovim" },
	{ "neanias/everforest-nvim", version = false },
	{ "sainnhe/everforest" },
	{ "kartikp10/noctis.nvim", dependencies = { "rktjmp/lush.nvim" } },
	{ "sainnhe/edge" },
	{ "folke/tokyonight.nvim", lazy = false },
	{ "dasupradyumna/midnight.nvim", lazy = false },
	{ "EdenEast/nightfox.nvim", lazy = false }, -- lazy
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "nightfox",
		},
	},
}
