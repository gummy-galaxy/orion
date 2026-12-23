local path = require("@std/path")

local manifest = require("@repository/pkg")

type DependencySpec = { sourceKind: string, source: string? }

-- Relative directories of the Luau workspace members declared as path
-- dependencies in the root `pkg.luau`, such as `workspace/orion-common`.
local function getMemberSources(dependencies: { [string]: DependencySpec }): { string }
	local sources: { string } = {}

	for _, spec in dependencies do
		if spec.sourceKind == "path" and spec.source then
			table.insert(sources, (spec.source:gsub("^%./", "")))
		end
	end

	table.sort(sources)
	return sources
end

local shippedMembers = getMemberSources(manifest.package.dependencies :: any)
local devMembers = getMemberSources(manifest.package.dev_dependencies :: any)

local luauMembers = table.clone(shippedMembers)
table.move(devMembers, 1, #devMembers, #luauMembers + 1, luauMembers)
table.sort(luauMembers)

local luauMemberPaths: { path.Path } = {}
for _, source in luauMembers do
	table.insert(luauMemberPaths, path.resolve(source))
end

-- Resolved paths the scripts in `.lute/` operate on directly. Scripts run from
-- the repository root, so every path resolves against it.
local CLI_PATH = path.resolve("workspace/orion-cli")

return {
	REPO_PATH = path.resolve("."),
	WORKSPACE_PATH = path.resolve("workspace"),
	LUAU_WORKSPACE_MEMBERS = luauMembers,
	LUAU_WORKSPACE_PATHS = luauMemberPaths,
	APP_PATH = path.resolve("workspace/orion-app"),
	CLI_PATH = CLI_PATH,
	COMMON_PATH = path.resolve("workspace/orion-common"),
	DESKTOP_PATH = path.resolve("workspace/orion-desktop"),
	BUILD_PATH = path.join(CLI_PATH, "build"),
	BUILD_OUTPUT = path.join(CLI_PATH, "build", "orion"),
}
