local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local getHeaderHeight = require("@root/groups/getHeaderHeight")

local geometry = OrionCommon.geometry

test.case("getHeaderHeight adds the header band only when a group has a header", function(assert)
	local group = OrionTesting.group("g", "Group")
	assert.eq(getHeaderHeight(group), geometry.GROUP_HEADER_HEIGHT)
	group.data.header = "   "
	assert.eq(getHeaderHeight(group), geometry.GROUP_HEADER_HEIGHT)
	group.data.header = "# Sprint 14"
	assert.eq(getHeaderHeight(group), geometry.GROUP_HEADER_HEIGHT + geometry.GROUP_HEADER_BAND)
end)
