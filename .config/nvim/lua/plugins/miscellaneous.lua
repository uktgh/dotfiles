return {
    { -- ssh tunneling and copying to clipboard
	'ojroques/vim-oscyank',
    },
    { -- git
	'tpope/vim-fugitive',
    },
    { -- css colors
	'brenoprata10/nvim-highlight-colors',

	config = function()
	    require('nvim-highlight-colors').setup({})
	end
    }
}
