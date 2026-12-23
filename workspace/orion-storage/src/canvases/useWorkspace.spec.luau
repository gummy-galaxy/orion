local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local createWorkspace = require("@root/canvases/createWorkspace")
local getWorkspaces = require("@root/canvases/getWorkspaces")
local useWorkspace = require("@root/canvases/useWorkspace")

test.case("useWorkspace makes a listed workspace the active one", function(assert)
	local root = OrionTesting.directory("use")
	createWorkspace(root, "work", nil)
	useWorkspace(root, "work")
	assert.eq(getWorkspaces(root).active, "work")

	assert.throwsWith("unknown canvas: gone", function()
		useWorkspace(root, "gone")
	end)
end)
