return {
	luau = {
		languagemode = "strict",
		aliases = {
			lute = "~/.lute/typedefs/1.0.1/lute",
			std = "~/.lute/typedefs/1.0.1/std",
			lpm = "./.lpm",
			batteries = "@lpm/batteries@v1.0.1-nightly.20261219",
			workspace = "./workspace",
			repository = "./",
		},
	},
	lute = {
		lint = {
			rulepaths = { "./.lute/lints" },
			ruleconfigs = {
				if_same_then_else = { off = false },
			},
		},
	},
}
