local test = require("@std/test")

local getRefFor = require("@root/refs/getRefFor")
local testing = require("@workspace/orion-testing/src")

test.case("refFor parses pull keys", function(assert)
	local public = getRefFor(testing.task("a", "A", "todo", nil, {
		refs = { { source = "github", kind = "pull", key = "Flipbook-Labs/Flipbook#5" } },
	}))
	assert.eq(public, { owner = "Flipbook-Labs", name = "Flipbook", number = 5 })

	local private = getRefFor(testing.task("b", "B", "todo", nil, {
		refs = { { source = "github", kind = "pull", key = "github.example.com/Roblox/avatar#2" } },
	}))
	assert.eq(private, { owner = "Roblox", name = "avatar", number = 2, host = "github.example.com" })

	assert.eq(getRefFor(testing.task("c", "C", "todo")), nil)
end)
