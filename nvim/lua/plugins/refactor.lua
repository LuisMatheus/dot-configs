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
			{ "<leader>r", mode = { "x" }, desc = "Refactor" },
			{
				"<leader>re",
				"[<cmd>lua require('refactoring').refactor('Extract Function')<CR>]",
				mode = { "x" },
				desc = "Extract Function",
			},
			{
				"<leader>rf",
				"[<cmd>lua require('refactoring').refactor('Extract Function To File')<CR>]",
				mode = { "x" },
				desc = "Extract Function To File",
			},
			{
				"<leader>rv",
				"[<cmd>lua require('refactoring').refactor('Extract Variable')<CR>]",
				mode = { "x" },
				desc = "Extract Variable",
			},
			{
				"<leader>rI",
				"[<cmd>lua require('refactoring').refactor('Inline Function')<CR>]",
				mode = { "x" },
				desc = "Inline Function",
			},
			{
				"<leader>ri",
				"[<cmd>lua require('refactoring').refactor('Inline Variable')<CR>]",
				mode = { "x" },
				desc = "Inline Variable",
			},
			{
				"<leader>rb",
				"[<cmd>lua require('refactoring').refactor('Extract Block')<CR>]",
				mode = { "x" },
				desc = "Extract Block",
			},
			{
				"<leader>rbf",
				"[<cmd>lua require('refactoring').refactor('Extract Block To File')<CR>]",
				mode = { "x" },
				desc = "Extract Block To File",
			},
		},
	},
}
