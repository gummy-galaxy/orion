local adapterTypes = require("@root/types")
local orionCommon = require("@workspace/orion-common/src")

export type Entry = {
	input: string,
	resolved: orionCommon.ResolvedRef?,
	record: adapterTypes.Record?,
	error: string?,
}

-- status is "added", "existing", or "failed". Dry runs say "added" for cards
-- they would add.
export type Outcome = {
	input: string,
	status: string,
	id: string?,
	label: string?,
	error: string?,
}

-- status is "existing" when a card already tracks the ref, or "found" for a
-- card that hasn't been added yet.
export type CardLookup = {
	status: string,
	item: orionCommon.Item,
}

export type Report = {
	dryRun: boolean,
	baseRevision: number,
	revision: number,
	outcomes: { Outcome },
}

return nil
