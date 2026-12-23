local OrionCommon = require("@workspace/orion-common/src")

type ResolvedRef = OrionCommon.ResolvedRef
type Source = OrionCommon.Source

local JIRA_KEY = "^%u[%u%d_]*%-%d+$"

local function refFromKey(key: string, source: Source): ResolvedRef?
	if not key:match(JIRA_KEY) then
		return nil
	end

	return {
		ref = {
			source = source.id,
			kind = "issue",
			key = key,
			url = if source.browse then `{source.browse}/{key}` else nil,
		},
	}
end

return refFromKey
