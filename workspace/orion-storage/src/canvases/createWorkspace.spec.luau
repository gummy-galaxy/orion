local fs = require("@std/fs")
local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local createWorkspace = require("@root/canvases/createWorkspace")
local getDocPath = require("@root/canvases/getDocPath")
local getWorkspaceDir = require("@root/canvases/getWorkspaceDir")
local getWorkspaces = require("@root/canvases/getWorkspaces")

test.case("createWorkspace lists the workspace and writes its empty data file", function(assert)
	local root = OrionTesting.directory("create")
	local list = createWorkspace(root, nil, "Focus areas")

	assert.eq(list.workspaces[2].name, "focus-areas")
	assert.eq(list.workspaces[2].label, "Focus areas")
	assert.eq(getWorkspaces(root).workspaces[2].name, "focus-areas")
	assert.eq(fs.exists(getDocPath(getWorkspaceDir(root, "focus-areas"))), true)
end)

test.case("createWorkspace refuses a name that's taken", function(assert)
	local root = OrionTesting.directory("create-taken")
	createWorkspace(root, "work", nil)

	assert.throwsWith("canvas already exists: work", function()
		createWorkspace(root, "work", "Work")
	end)
end)
