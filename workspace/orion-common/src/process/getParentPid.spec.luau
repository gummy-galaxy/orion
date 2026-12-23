local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getParentPid = require("@root/process/getParentPid")

test.case("getParentPid reads the parent from ps", function(assert)
	local function run(argv: { string })
		assert.eq(table.concat(argv, " "), "ps -o ppid= -p 42")
		return OrionTesting.result(true, "  7\n")
	end

	assert.eq(getParentPid(run, 42), 7)
end)

test.case("getParentPid returns nil when ps fails", function(assert)
	local function run(_argv: { string })
		return OrionTesting.result(false, "")
	end

	assert.eq(getParentPid(run, 42), nil)
end)
