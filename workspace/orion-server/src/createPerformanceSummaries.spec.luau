local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTelemetry = require("@workspace/orion-telemetry/src")
local OrionTesting = require("@workspace/orion-testing/src")
local createPerformanceSummaries = require("@root/createPerformanceSummaries")
local deriveTimed = require("@root/deriveTimed")

local drainTelemetryQueue = OrionTelemetry.drainTelemetryQueue
local getBuild = OrionCommon.getBuild
local telemetryConstants = OrionTelemetry.constants
local writeTelemetryConsent = OrionTelemetry.writeTelemetryConsent

local NOW = "2026-10-30T12:00:00Z"
local RELEASE = getBuild("e87813e")

test.case("each timed metric is summarized with the canvas size, then starts over", function(assert)
	local root = OrionTesting.directory("performance-summaries")
	writeTelemetryConsent(root, true)
	local performanceSummaries = createPerformanceSummaries(root, { environment = {}, build = RELEASE })

	deriveTimed(
		OrionTesting.createDoc({ OrionTesting.task("a", "First", "todo"), OrionTesting.task("b", "Second", "todo") }),
		performanceSummaries
	)
	performanceSummaries.record("server_flush", 8)
	performanceSummaries.record("server_flush", 20)

	assert.eq(performanceSummaries.queue(), 2)

	local events = drainTelemetryQueue(root, NOW)
	assert.eq(events[1].properties.metric, "derive")
	assert.eq(events[1].properties.sample_count, 1)
	assert.eq(events[1].properties.card_count, 2)
	assert.eq(events[2].properties.metric, "server_flush")
	assert.eq(events[2].properties.max_ms, 20)
	assert.eq(performanceSummaries.queue(), 0)
end)

test.case("closing queues the last stretch once", function(assert)
	local root = OrionTesting.directory("performance-summaries-close")
	writeTelemetryConsent(root, true)
	local performanceSummaries = createPerformanceSummaries(root, { environment = {}, build = RELEASE })

	performanceSummaries.record("derive", 3)
	performanceSummaries.close()
	performanceSummaries.record("derive", 4)
	performanceSummaries.close()

	local events = drainTelemetryQueue(root, NOW)
	assert.eq(#events, 1)
	assert.eq(events[1].properties.p50_ms, 3)
end)

test.case("samples past the cap still count toward sample_count", function(assert)
	local root = OrionTesting.directory("performance-summaries-cap")
	writeTelemetryConsent(root, true)
	local performanceSummaries = createPerformanceSummaries(root, { environment = {}, build = RELEASE })

	for _ = 1, telemetryConstants.MAX_PERFORMANCE_SAMPLES + 5 do
		performanceSummaries.record("derive", 1)
	end
	performanceSummaries.queue()

	assert.eq(drainTelemetryQueue(root, NOW)[1].properties.sample_count, telemetryConstants.MAX_PERFORMANCE_SAMPLES + 5)
end)
