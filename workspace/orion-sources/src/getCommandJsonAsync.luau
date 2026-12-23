local json = require("@std/json")

local orionCommon = require("@workspace/orion-common/src")

type CommandRunner = orionCommon.CommandRunner

local function getCommandJsonAsync(run: CommandRunner, argv: { string }): json.Value
	local result = run(argv)
	assert(result.ok, `{argv[1]} failed: {result.stderr}`)
	local succeeded, value = pcall(json.deserialize, result.stdout)
	assert(succeeded, `{argv[1]} returned invalid JSON`)
	return value :: json.Value
end

return getCommandJsonAsync
