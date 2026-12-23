local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local checkReconnect = require("@root/links/checkReconnect")

test.case("checkReconnect allows one link in and one out, and refuses more", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task("a", "A", "todo"),
		OrionTesting.task("b", "B", "todo"),
		OrionTesting.task("c", "C", "todo"),
		OrionTesting.task("d", "D", "todo"),
	}, { { "a", "b" }, { "b", "c" }, { "d", "c" } })
	checkReconnect(doc, "b")
	checkReconnect(doc, "a")
	assert.throwsWith('"c" needs at most one incoming and one outgoing link to reconnect', function()
		checkReconnect(doc, "c")
	end)
end)
