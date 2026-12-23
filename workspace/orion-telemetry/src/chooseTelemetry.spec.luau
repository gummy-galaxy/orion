local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local appendTelemetryQueue = require("@root/appendTelemetryQueue")
local chooseTelemetry = require("@root/chooseTelemetry")
local drainTelemetryQueue = require("@root/drainTelemetryQueue")

local getBuild = OrionCommon.getBuild

local NOW = "2026-10-30T12:00:00Z"
local RELEASE = getBuild("e87813e")

test.case("opting in queues one event saying where", function(assert)
	local root = OrionTesting.directory("choose-telemetry")

	chooseTelemetry(root, true, "cli", {}, RELEASE)
	chooseTelemetry(root, true, "app", {}, RELEASE)

	local events = drainTelemetryQueue(root, NOW)

	assert.eq(#events, 1)
	assert.eq(events[1].name, "telemetry_opted_in")
	assert.eq(events[1].properties.surface, "cli")
end)

test.case("opting out queues nothing", function(assert)
	local root = OrionTesting.directory("choose-telemetry-off")

	chooseTelemetry(root, false, "app", {}, RELEASE)

	assert.eq(#drainTelemetryQueue(root, NOW), 0)
end)

test.case("opting out deletes events still waiting to be sent", function(assert)
	local root = OrionTesting.directory("choose-telemetry-clear")

	chooseTelemetry(root, true, "cli", {}, RELEASE)
	appendTelemetryQueue(root, { { name = "cli_command_ran", timestamp = NOW, properties = {} } })
	chooseTelemetry(root, false, "cli", {}, RELEASE)
	chooseTelemetry(root, true, "cli", {}, RELEASE)

	local events = drainTelemetryQueue(root, NOW)

	assert.eq(#events, 1)
	assert.eq(events[1].name, "telemetry_opted_in")
end)

test.case("dev builds and overrides record the choice but queue nothing", function(assert)
	local devRoot = OrionTesting.directory("choose-telemetry-dev")
	assert.eq(chooseTelemetry(devRoot, true, "app", {}, getBuild("dev")).choice, "on")
	assert.eq(#drainTelemetryQueue(devRoot, NOW), 0)

	local overrideRoot = OrionTesting.directory("choose-telemetry-override")
	assert.eq(chooseTelemetry(overrideRoot, true, "cli", { DO_NOT_TRACK = "1" }, RELEASE).choice, "on")
	assert.eq(#drainTelemetryQueue(overrideRoot, NOW), 0)
end)
