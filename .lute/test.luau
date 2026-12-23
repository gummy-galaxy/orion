--[[
	Runs Orion's Luau test suite. With no arguments, runs every Luau workspace
	member and `.lute/`. Any arguments replace that default list and pass
	straight to `lute test`, so you can run a single package or spec.
]]
local process = require("@std/process")

local orionCommon = require("@workspace/orion-common/src")
local project = require("@repository/project")

local run = orionCommon.run
local runScript = orionCommon.runScript

runScript(function()
	local args: { string } = { "test" }

	if #process.args > 1 then
		for index = 2, #process.args do
			table.insert(args, process.args[index])
		end
	else
		for _, member in project.LUAU_WORKSPACE_MEMBERS do
			table.insert(args, member)
		end

		table.insert(args, ".lute")
	end

	run("lute", args)
end)
