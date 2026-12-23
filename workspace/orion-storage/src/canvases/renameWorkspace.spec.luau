local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local createWorkspace = require("@root/canvases/createWorkspace")
local getWorkspaces = require("@root/canvases/getWorkspaces")
local renameWorkspace = require("@root/canvases/renameWorkspace")

test.case("renameWorkspace changes only the label", function(assert)
	local root = OrionTesting.directory("rename")
	createWorkspace(root, "work", nil)
	renameWorkspace(root, "work", "Day job")

	local list = getWorkspaces(root)
	assert.eq(list.workspaces[2].name, "work")
	assert.eq(list.workspaces[2].label, "Day job")
	assert.throwsWith("label must be nonempty", function()
		renameWorkspace(root, "work", " ")
	end)
end)
