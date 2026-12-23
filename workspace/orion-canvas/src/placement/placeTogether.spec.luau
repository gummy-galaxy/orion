local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local placeTogether = require("@root/placement/placeTogether")

local geometry = OrionCommon.geometry

local pitch = geometry.TASK_WIDTH + geometry.GAP.inner.x

test.case("placeTogether lays a chain added together out in a row", function(assert)
	local group = OrionTesting.group("g", "G")
	group.width = 2000
	local first = OrionTesting.task("a", "A", "todo", "g")
	local second = OrionTesting.task("b", "B", "todo", "g")
	local third = OrionTesting.task("c", "C", "todo", "g")
	-- Where each landed before its links were known.
	second.position = { x = 900, y = 600 }
	third.position = { x = 32, y = 78 }
	local doc = OrionTesting.createDoc({ group, first, second, third }, { { "a", "b" }, { "b", "c" } })
	placeTogether(doc, { "a", "b", "c", "gone" })
	assert.eq(first.position, { x = geometry.GROUP_PADDING, y = geometry.GROUP_HEADER_HEIGHT })
	assert.eq(second.position, { x = geometry.GROUP_PADDING + pitch, y = geometry.GROUP_HEADER_HEIGHT })
	assert.eq(third.position, { x = geometry.GROUP_PADDING + pitch * 2, y = geometry.GROUP_HEADER_HEIGHT })
end)
