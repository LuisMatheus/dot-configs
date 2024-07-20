return {
	"neovim/nvim-lspconfig",
	opts = {
		servers = {
			tsserver = {
				keys = {
					{ "<leader>co", "<cmd>TypescriptOrganizeImports<CR>", desc = "Organize Imports" },
					{ "<leader>cR", "<cmd>TypescriptRenameFile<CR>", desc = "Rename File" },
					{ "<leader>ci", "<cmd>TypescriptAddMissingImportsCR>", desc = "Add Missing Imports" },
					{ "<leader>cu", "<cmd>TypescriptRemoveUnused<cr>", desc = "Remove Unused" },
					{ "<leader>cS", "<cmd>TermExec cmd='npm start dev'<CR>", desc = "Start NPM" },
				},
			},
			-- É o nome do lado do programa no mason
			lua_ls = {
				keys = {},
			},
			jdtls = {
				keys = {
					{ "<leader>ce", "<cmd>lua require('jdtls').extract_variable()<CR>", desc = "Extract Variable" },
					{ "<leader>ci", "<cmd>lua require('jdtls').extract_method()<CR>", desc = "Extract Method" },
					{ "<leader>co", "<cmd>lua require('jdtls').organize_imports()<CR>", desc = "Organize Imports" },
					{ "<leader>cS", "<cmd>TermExec cmd='mvn clean install spring-boot:run'<CR>", desc = "Start Spring Boot" },
				},
			},
			bashls = {
				keys = {
					{ "<leader>cS", "<cmd>TermExec cmd='bash %'<CR>", desc = "Start Bash" },
				},
			},
			pyright = {
				keys = {
					{ "<leader>cS", "<cmd>TermExec cmd='python3 %'<CR>", desc = "Start Python" },
					{ "<leader>cE", "<cmd>!pip freeze > requirements.txt <CR>", desc = "Export requirements" },
					{ "<leader>cI", "<cmd>TermExec cmd='pip install -r requirements.txt' <CR>", desc = "Import requirements" },
				},
			},
			metals = {
				keys = {
					{ "<leader>cS", "<cmd>TermExec cmd='sbt run' <CR>", desc = "Run sbt" },
				},
			},
		},
	},
}
