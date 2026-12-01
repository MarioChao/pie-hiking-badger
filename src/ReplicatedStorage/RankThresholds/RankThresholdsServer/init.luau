--!strict

-- Rank Thresholds


---------- Main module ----------

local RunService = game:GetService("RunService")

-- Validate environment
if not RunService:IsServer() then
    warn(`[Rank Thresholds Server]: Module should only be required from the server.`)
end


---------- Types ----------

export type BadgeTierInfo = {
    badgeId: number,
    placeId: number,
    tier: number,
    badgeName: string,
    gameName: string,
    creator: string,
}

export type MinBadgeCondition = {
    badgeTier: number,
    minimumBadges: number,
}

export type RankTreshold = {
    rankTitle: string,
    conditions: {MinBadgeCondition},
}


---------- Constants ----------

local Constants = {}

do
    local _PieHikingTiers = script:WaitForChild("pie-hiking-tiers")
    Constants.rawBadgeTierInfos = require(_PieHikingTiers:WaitForChild("tiered-badges"))
    Constants.rankThresholds = require(_PieHikingTiers:WaitForChild("tiered-ranks"))
end

table.freeze(Constants.rawBadgeTierInfos)
table.freeze(Constants.rankThresholds)


---------- Globals ----------

local Globals = {}

Globals.filteredBadgeTierInfos = {} :: {BadgeTierInfo}
Globals.badgeId_tierInfo = {} :: {[string]: BadgeTierInfo}
Globals.tier_badgeIds = {} :: {[number]: {number}}
Globals.rankPriority = {} :: {[string]: number}
Globals.badgeId_placeId = {} :: {[string]: number}


---------- Local functions ----------

local getFilteredBadgeTierInfos
local setUpBadgeTierInfos
local setUpBadgeTierIds
local setUpRankPriority
local setUpBadgePlaceId

getFilteredBadgeTierInfos = function()
    local result = {} :: {BadgeTierInfo}

    -- Store filtered badge infos
    for _, badgeInfo in Constants.rawBadgeTierInfos do
        -- Validate in badger
        if badgeInfo.isInBadger ~= "TRUE" then
            continue
        end

        -- Get numerical fields
        local badgeId = tonumber(badgeInfo.badgeId)
        local placeId = tonumber(badgeInfo.placeId)
        local tier = tonumber(badgeInfo.tier)
        if not (badgeId and placeId and tier) then
            continue
        end

        -- Store badge info
        table.insert(result, {
            badgeId = badgeId,
            placeId = placeId,
            tier = tier,
            badgeName = badgeInfo.badgeName,
            gameName = badgeInfo.gameName,
            creator = badgeInfo.creator,
        })
    end
    return result
end

setUpBadgeTierInfos = function()
    Globals.badgeId_tierInfo = {}
    for _, badgeInfo in Globals.filteredBadgeTierInfos do
        Globals.badgeId_tierInfo[tostring(badgeInfo.badgeId)] = badgeInfo
    end
end

setUpBadgeTierIds = function()
    Globals.tier_badgeIds = {}
    for i = 1, 10 do
        table.insert(Globals.tier_badgeIds, {})
    end

    -- Store badge ids in each tier
    for _, badgeInfo in Globals.filteredBadgeTierInfos do
        -- Get badge info
        local badgeId = badgeInfo.badgeId
        local tier = badgeInfo.tier

        -- Resize table to fit new tier
        while tier > #Globals.tier_badgeIds do
            table.insert(Globals.tier_badgeIds, {})
        end

        -- Store badge id
        table.insert(Globals.tier_badgeIds[tier], badgeId)
    end
end

setUpRankPriority = function()
    Globals.rankPriority = {}
    local maxIndex = #Constants.rankThresholds
    for index, rankThreshold in Constants.rankThresholds do
        Globals.rankPriority[rankThreshold.rankTitle] = maxIndex - index
    end
end

setUpBadgePlaceId = function()
    Globals.badgeId_placeId = {}
    for _, badgeInfo in Globals.filteredBadgeTierInfos do
        -- Get badge info
        local badgeId = badgeInfo.badgeId
        local placeId = badgeInfo.placeId

        -- Store place id
        Globals.badgeId_placeId[tostring(badgeId)] = placeId
    end
end


---------- Calling functions ----------

Globals.filteredBadgeTierInfos = getFilteredBadgeTierInfos()
table.freeze(Globals.filteredBadgeTierInfos)

setUpBadgeTierInfos()
table.freeze(Globals.badgeId_tierInfo)

setUpBadgeTierIds()
table.freeze(Globals.tier_badgeIds)

setUpRankPriority()
table.freeze(Globals.rankPriority)

setUpBadgePlaceId()
table.freeze(Globals.badgeId_placeId)


---------- Module ----------

local RankThresholds = {}


----- Module fields -----

RankThresholds.badgeTierInfos = Globals.filteredBadgeTierInfos
RankThresholds.badgeId_tierInfo = Globals.badgeId_tierInfo
RankThresholds.badgeTierIds = Globals.tier_badgeIds
RankThresholds.badgePlaceId = Globals.badgeId_placeId

RankThresholds.rankThresholds = Constants.rankThresholds
RankThresholds.rankPriority = Globals.rankPriority


---------- Return module ----------

table.freeze(RankThresholds)
return RankThresholds
