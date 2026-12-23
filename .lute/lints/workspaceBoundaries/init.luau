--[[
	Enforces package boundaries across Orion's Luau workspace on top-level
	`local ... = require("...")` statements:

	1. A file inside `workspace/<package>/src/` must require its own modules
	   with `@root/...` rather than `@workspace/<package>/...`.
	2. Any require into a Luau workspace member must target its public entry
	   point (`@workspace/<package>/src`), never an internal file under `src/`.
	3. A file inside `workspace/<package>/src/` may only require workspace
	   packages declared in `<package>/pkg.luau`, as recorded in
	   `pkg.lock.luau`. Files ending in `.spec.luau` may also require root
	   `dev_dependencies`, such as `orion-testing`.
]]
local lintTypes = require("@std/commands/lint/types")
local path = require("@std/path")
local syntax = require("@std/syntax")

local pkgLock = require("@repository/pkg.lock") :: any

local name = "workspace_boundaries"

type LockPackage = {
	sourceKind: string,
	dependencies: { [string]: string }?,
}

local workspaceMembers: { [string]: { [string]: boolean } } = {}
local devMembers: { [string]: boolean } = {}

for member, package in (pkgLock.packages or {}) :: { [string]: LockPackage } do
	if package.sourceKind == "path" then
		local deps: { [string]: boolean } = {}

		for dep in package.dependencies or {} do
			deps[dep] = true
		end

		workspaceMembers[member] = deps
	end
end

for member in (pkgLock.devDependencies or {}) :: { [string]: string } do
	if workspaceMembers[member] then
		devMembers[member] = true
	end
end

local function getRequirePath(statement: syntax.CstStat): string?
	if statement.tag ~= "local" then
		return nil
	end

	local values = (statement :: syntax.CstStatLocal).values

	if #values ~= 1 then
		return nil
	end

	local value = values[1]

	if value.tag == "cast" then
		value = (value :: syntax.CstExprTypeAssertion).operand
	end

	if value.tag ~= "call" then
		return nil
	end

	local call = value :: syntax.CstExprCall

	if call.func.tag ~= "global" or (call.func :: syntax.CstExprGlobal).name.text ~= "require" then
		return nil
	end

	if #call.arguments ~= 1 or call.arguments[1].tag ~= "string" then
		return nil
	end

	return (call.arguments[1] :: syntax.CstExprConstantString).value.text
end

-- Returns the workspace package name and whether the file is a `.spec.luau`
-- test, or `(nil, false)` when the file has no path or sits outside a Luau
-- workspace member's `src/` folder.
local function getSourceMember(sourcepath: path.Path?): (string?, boolean)
	if not sourcepath then
		return nil, false
	end

	local normalized = path.format(sourcepath):gsub("\\", "/")
	local member = normalized:match("/workspace/([^/]+)/src/") or normalized:match("^workspace/([^/]+)/src/")

	if not member or not workspaceMembers[member] then
		return nil, false
	end

	return member, normalized:sub(-10) == ".spec.luau"
end

local function lint(cst: syntax.CstStatBlock, sourcepath: path.Path?): { lintTypes.LintViolation }
	local violations: { lintTypes.LintViolation } = {}
	local sourceMember, isSpec = getSourceMember(sourcepath)

	for _, statement in cst.statements do
		local requirePath = getRequirePath(statement)

		if not requirePath or requirePath:sub(1, 11) ~= "@workspace/" then
			continue
		end

		local rest = requirePath:sub(12)
		local targetMember, subpath = rest:match("^([^/]+)/(.+)$")

		if not targetMember then
			targetMember = rest
			subpath = nil
		end

		if not workspaceMembers[targetMember :: string] then
			continue
		end

		local target = targetMember :: string
		local message: string? = nil

		if sourceMember == target then
			message = `require modules inside "{target}" with "@root/..." instead of "{requirePath}"`
		elseif subpath ~= "src" then
			message = `require "{target}" through "@workspace/{target}/src" instead of reaching into "{requirePath}"`
		elseif sourceMember then
			local allowed = workspaceMembers[sourceMember]
			local isAllowed = allowed[target] or (isSpec and devMembers[target])

			if not isAllowed then
				message = `"{sourceMember}" does not declare "{target}" in its pkg.luau dependencies`
			end
		end

		if message then
			local violation: lintTypes.LintViolation = {
				lintname = name,
				location = statement.location,
				message = message,
				severity = "warning",
				sourcepath = sourcepath,
			}

			table.insert(violations, violation)
		end
	end

	return violations
end

local rule: lintTypes.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
