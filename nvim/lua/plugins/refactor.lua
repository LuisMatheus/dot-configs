return {
	{
		"ThePrimeagen/refactoring.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		config = function()
			require("refactoring").setup({
				prompt_func_return_type = {
					go = true,
					cpp = true,
					c = true,
					java = true,
				},
				show_success_message = true,
			})
		end,
		keys = {
			{
				"<leader>z",
				function()
					require("telescope").extensions.refactoring.refactors()
				end,
				mode = { "x" },
				desc = "Refactor",
			},
		},
	},
}
