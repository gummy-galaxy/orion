local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local createScope = require("@root/query/createScope")

test.case("every group gets its labels from the top level down", function(assert)
	local scope = createScope(OrionTesting.createDoc({
		OrionTesting.group("inner", "Inner", "outer"),
		OrionTesting.group("outer", "Outer"),
		OrionTesting.task("card", "Card", "todo", "inner"),
	}))
	assert.eq(scope.groupPaths.outer, { "Outer" })
	assert.eq(scope.groupPaths.inner, { "Outer", "Inner" })
	assert.eq(scope.groupPaths.card, nil)
	assert.eq(scope.derived.status.card, "ready")
end)

test.case("groups nested in each other stop the walk", function(assert)
	local scope = createScope(OrionTesting.createDoc({
		OrionTesting.group("a", "A", "b"),
		OrionTesting.group("b", "B", "a"),
	}))
	assert.eq(scope.groupPaths.a, { "B", "A" })
	assert.eq(scope.groupPaths.b, { "B" })
end)
