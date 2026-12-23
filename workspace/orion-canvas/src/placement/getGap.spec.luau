local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local getGap = require("@root/placement/getGap")

local geometry = OrionCommon.geometry

test.case("getGap uses the inner gap inside a group and the wider one at the top level", function(assert)
	assert.eq(getGap("g"), geometry.GAP.inner)
	assert.eq(getGap(nil), geometry.GAP.top)
end)
