return {
    'nvim-treesitter/nvim-treesitter',
    
    branch = "master",
    build = ":TSUpdate",

    config = function() 
	require("nvim-treesitter.configs").setup({
	    highlight = { enable = true },
	    indent = { enable = true },
	    autotage = { enable = true },

	    ensure_installed = {
		"rust",
		"python",
		"cpp",
		"c",
		"lua",
		"java",
	    },

	    auto_install = false,
	})
    end
}
