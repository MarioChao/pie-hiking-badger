--!strict
-- Rank Thresholds Module Script


---------- Validate environment ----------

local RunService = game:GetService("RunService")

if RunService:IsClient() then
	local RankThreshold_RemoteFunction = script:WaitForChild("RankThreshold_RemoteFunction")
	return RankThreshold_RemoteFunction:InvokeServer("Get Rank Thresholds") :: RankThresholds
end


---------- Types ----------

type BadgeTierInfo = {
	badgeId: number,
	placeId: number,
	tier: number,
	badgeName: string,
	gameName: string,
	creator: string,
}

type MinBadgeCondition = {
	badgeTier: number,
	minimumBadges: number,
}

type RankThreshold = {
	rankTitle: string,
	conditions: {MinBadgeCondition},
}

type RankThresholds = {
	badgeTierInfos: {BadgeTierInfo},
	badgeId_tierInfo: {[string]: BadgeTierInfo},
	badgeTierIds: {{number}},
	badgePlaceId: {[string]: number},
	rankThresholds: {RankThreshold},
	rankPriority: {[string]: number},
}


---------- Return module ----------

return require(script:WaitForChild("RankThresholdsServer")) :: RankThresholds
