return {
	{ "nvim-tree/nvim-web-devicons", lazy = true },
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,

		---@module "snacks"
		---@type snacks.Config
		opts = {
			bigfile = { enabled = true },
			dashboard = {
				preset = {
					header = [[
                                                                   
      ████ ██████           █████      ██                    
     ███████████             █████                            
     █████████ ███████████████████ ███   ███████████  
    █████████  ███    █████████████ █████ ██████████████  
   █████████ ██████████ █████████ █████ █████ ████ █████  
 ███████████ ███    ███ █████████ █████ █████ ████ █████ 
██████  █████████████████████ ████ █████ █████ ████ ██████]],
				},
				sections = {
					{ section = "terminal", cmd = "exec tty-clock -t -c", height = 11, padding = 1 },
					-- { section = "header" },
					{ section = "keys", padding = 2, gap = 1 },
					{
						section = "recent_files",
						icon = "",
						title = "Recet Files",
						indent = 2,
						padding = 1,
					},
					{ section = "startup" },
				},
			},
			explorer = { enabled = true },
			indent = { animate = { enabled = false } },
			input = { enabled = true },
			notifier = { enabled = true },
			picker = {
				sources = {
					explorer = {
						hidden = true,
						ignored = true,
						auto_close = true,
						layout = { layout = { position = "right" } },
						win = {
							list = {
								keys = { ["<C-q>"] = { "close", mode = { "n", "i" } } },
								input = { keys = { ["<C-q>"] = { "close", mode = { "n", "i" } } } },
							},
						},
					},
				},
			},
			quickfile = { enabled = true },
			scope = { enabled = false },
			-- scroll = { enabled = true },
			statuscolumn = { enabled = true },
			words = { enabled = true },
		},
	},
}
