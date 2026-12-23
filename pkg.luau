-- The root has no name or version, which makes it a virtual package: it isn't
-- a package itself, and its path dependencies are Orion's Luau workspace
-- members. Runtime members sit in `dependencies`, while `dev_dependencies`
-- holds test-only packages that the `workspace_boundaries` lint restricts to
-- `.spec.luau` files.

local PRUNED_FILES = {
	"*.spec.luau",
}

local memberFiles = { "src/**" }
for _, pattern in PRUNED_FILES do
	table.insert(memberFiles, `!{pattern}`)
end

return {
	package = {
		-- Each member's `pkg.luau` reads its version and files from this one,
		-- so they stay in step. The version can't live on the root itself,
		-- because then the root wouldn't be virtual.
		metadata = {
			-- Orion's version. Changewrite, the release-notes and version tool
			-- configured in `changewrite.luau`, bumps this alongside the other
			-- manifests listed there.
			version = "0.1.0",
			memberFiles = memberFiles,
		},
		dependencies = {
			["orion-canvas"] = { sourceKind = "path", source = "./workspace/orion-canvas" },
			["orion-cli"] = { sourceKind = "path", source = "./workspace/orion-cli" },
			["orion-common"] = { sourceKind = "path", source = "./workspace/orion-common" },
			["orion-server"] = { sourceKind = "path", source = "./workspace/orion-server" },
			["orion-sources"] = { sourceKind = "path", source = "./workspace/orion-sources" },
			["orion-storage"] = { sourceKind = "path", source = "./workspace/orion-storage" },
			["orion-telemetry"] = { sourceKind = "path", source = "./workspace/orion-telemetry" },

			Archivist = {
				rev = "v0.3.1",
				sourceKind = "github",
				source = "https://github.com/flipbook-labs/archivist",
			},
			batteries = {
				rev = "v1.0.1-nightly.20261219",
				sourceKind = "github",
				source = "https://github.com/luau-lang/lute",
				target = "batteries",
			},
		},
		dev_dependencies = {
			["orion-testing"] = { sourceKind = "path", source = "./workspace/orion-testing" },
		},
	},
}
