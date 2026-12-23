local path = require("@std/path")
local syntax = require("@std/syntax")
local test = require("@std/test")

local workspaceBoundaries = require("@repository/.lute/lints/workspaceBoundaries")

local function lintLines(source: string, filePath: string?): { number }
	local parsed = syntax.parse(source)
	local sourcePath = if filePath then path.parse(filePath) else nil
	local violations = workspaceBoundaries.lint(parsed.root, sourcePath, {
		globals = {},
		options = {},
		eof = parsed.eof,
	})
	local lines: { number } = {}

	for _, violation in violations do
		table.insert(lines, violation.location.beginLine)
	end

	return lines
end

test.case("allows requiring a declared dependency through its public entry point", function(assert)
	local source = 'local OrionCommon = require("@workspace/orion-common/src")\n'
	assert.eq(lintLines(source, "workspace/orion-canvas/src/derive.luau"), {})
end)

test.case("flags reaching into a workspace package's internal modules", function(assert)
	local source = 'local types = require("@workspace/orion-common/src/types")\n'
	assert.eq(lintLines(source, "workspace/orion-canvas/src/derive.luau"), { 1 })
	assert.eq(lintLines(source, ".lute/build.luau"), { 1 })
end)

test.case("flags requiring an undeclared workspace dependency", function(assert)
	local source = 'local OrionStorage = require("@workspace/orion-storage/src")\n'
	assert.eq(lintLines(source, "workspace/orion-canvas/src/derive.luau"), { 1 })
end)

test.case("flags requiring a package's own modules via @workspace", function(assert)
	local source = 'local OrionCanvas = require("@workspace/orion-canvas/src")\n'
	assert.eq(lintLines(source, "workspace/orion-canvas/src/derive.luau"), { 1 })

	local internal = 'local derive = require("@workspace/orion-canvas/src/derive")\n'
	local parsed = syntax.parse(internal)
	local violations = workspaceBoundaries.lint(
		parsed.root,
		path.parse("workspace/orion-canvas/src/items/addItem.luau"),
		{ globals = {}, options = {}, eof = parsed.eof }
	)
	assert.eq(#violations, 1)
	assert.strContains(violations[1].message, "@root/...")
end)

test.case("allows dev_dependencies such as orion-testing in specs only", function(assert)
	local source = 'local OrionTesting = require("@workspace/orion-testing/src")\n'
	assert.eq(lintLines(source, "workspace/orion-canvas/src/derive.spec.luau"), {})
	assert.eq(lintLines(source, "workspace/orion-canvas/src/derive.luau"), { 1 })
end)
