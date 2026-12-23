local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local findRefreshSooner = require("@root/findRefreshSooner")

test.case("the cards in view refresh sooner", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task("api", "Land the API", "review"),
		OrionTesting.task("ship", "Ship", "todo"),
		OrionTesting.task("other", "Elsewhere", "todo"),
	}, { { "api", "ship" } })
	local sooner = findRefreshSooner(doc, { open = nil, selected = { "ship" } })

	assert.eq(sooner.ship, true)
	assert.eq(sooner.api, true)
	assert.eq(sooner.other, nil)
end)

test.case("nothing refreshes sooner while the app is closed", function(assert)
	local doc = OrionTesting.createDoc({ OrionTesting.task("api", "Land the API", "review") })

	assert.eq(next(findRefreshSooner(doc, nil)), nil)
end)
