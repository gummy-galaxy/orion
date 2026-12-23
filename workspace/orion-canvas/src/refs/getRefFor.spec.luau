local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getRefFor = require("@root/refs/getRefFor")

test.case("refFor parses pull keys", function(assert)
	local public = getRefFor(OrionTesting.task("a", "A", "todo", nil, {
		refs = { { source = "github", kind = "pull", key = "Flipbook-Labs/Flipbook#5" } },
	}))
	assert.eq(public, { owner = "Flipbook-Labs", name = "Flipbook", number = 5 })

	local private = getRefFor(OrionTesting.task("b", "B", "todo", nil, {
		refs = { { source = "github", kind = "pull", key = "github.example.com/Roblox/avatar#2" } },
	}))
	assert.eq(private, { owner = "Roblox", name = "avatar", number = 2, host = "github.example.com" })

	assert.eq(getRefFor(OrionTesting.task("c", "C", "todo")), nil)
end)
