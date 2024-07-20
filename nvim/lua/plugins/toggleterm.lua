return {
	{
		"akinsho/toggleterm.nvim",
		lazy = false,
		version = "*",
		config = true,
		cmd = "ToggleTerm",
		opts = {
			open_mapping = [[<F12>]],
			direction = "float",
			shell = vim.o.shell,
			close_on_exit = true,
		},
		keys = {
			{ "<F12>", "<cmd>ToggleTerm<cr>" },
			{ "<leader>m", "<cmd>TermExec cmd='btop'<CR>", mode = { "x", "n" }, desc = "btop" },
		},
	},
}
