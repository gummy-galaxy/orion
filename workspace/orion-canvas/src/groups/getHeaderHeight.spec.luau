local test = require("@std/test")

local getHeaderHeight = require("@root/groups/getHeaderHeight")
local orionCommon = require("@workspace/orion-common/src")
local testing = require("@workspace/orion-testing/src")

local geometry = orionCommon.geometry

test.case("getHeaderHeight adds the header band only when a group has a header", function(assert)
	local group = testing.group("g", "Group")
	assert.eq(getHeaderHeight(group), geometry.GROUP_HEADER_HEIGHT)
	group.data.header = "   "
	assert.eq(getHeaderHeight(group), geometry.GROUP_HEADER_HEIGHT)
	group.data.header = "# Sprint 14"
	assert.eq(getHeaderHeight(group), geometry.GROUP_HEADER_HEIGHT + geometry.GROUP_HEADER_BAND)
end)
