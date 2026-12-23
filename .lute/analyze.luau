local OrionCommon = require("@workspace/orion-common/src")
local project = require("@repository/project")

local run = OrionCommon.run
local runScript = OrionCommon.runScript

local sources: { string } = {
	".lute",
	"pkg.luau",
	"project.luau",
	"changewrite.luau",
	".config.luau",
}

for _, member in project.LUAU_WORKSPACE_MEMBERS do
	table.insert(sources, `{member}/src`)
	table.insert(sources, `{member}/pkg.luau`)
	table.insert(sources, `{member}/.config.luau`)
end

table.insert(sources, "workspace/orion-cli/cli.luau")

runScript(function()
	run("stylua", { "--check", table.unpack(sources) })
	-- Linting in parallel can crash Lute on Linux: its worker VMs race on
	-- thread references, so it segfaults or prints "Cannot resume a non-thread
	-- reference". Sequential linting avoids the workers.
	run("lute", { "lint", "--sequential", table.unpack(sources) })
	run("lute", { "check", table.unpack(sources) })
	-- The docs generator formats with the docs site's Prettier, so this needs
	-- `npm ci` in docs/ first.
	run("lute", { "run", "generate", "--check" })
end)
