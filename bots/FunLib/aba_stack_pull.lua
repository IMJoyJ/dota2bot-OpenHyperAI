-- aba_stack_pull.lua — Patch 7.42 Universal Jungle Stacking (Pos 1-5) + Sidelane Support Pulling.
-- Data from pak01_dir.vpk (creep_pull_timings.txt) & maps/dota.vpk (default_ents.vents_c): dx=sin(deg), dy=-cos(deg).
local J = require(GetScriptDirectory() .. '/FunLib/jmz_func')
local Strategy = require(GetScriptDirectory() .. '/FunLib/aba_strategy')
local SP = {}

-- Complete Patch 7.42 28-camp table (official Dota Plus stack/pull timings & vectors)
-- ctype: 0=small, 1=medium, 2=large, 3=ancient
local CAMPS_742 = {
	-- Dire camps (14)
	{ name="neutralcamp_evil_1",  team=TEAM_DIRE,    ctype=2, loc=Vector(-4823.9,  3914.8, 179.7), stackStart=54, stackEnd=56, stackDeg=40,  sdx= 0.6428, sdy=-0.7660, radiant_pull={p1=17, p1e=21, p2=46, p2e=48, deg=275, dx=-0.9962, dy=-0.0872}, dire_pull={p1=27, p1e=29, p2=57, p2e=59, deg=220, dx=-0.6428, dy= 0.7660} },
	{ name="neutralcamp_evil_2",  team=TEAM_DIRE,    ctype=0, loc=Vector(-3910.8,  4829.3, 128.0), stackStart=55.2, stackEnd=57.0, stackDeg=246, sdx=-0.9150, sdy=-0.4035, dire_pull={p1=21, p1e=23, p2=51, p2e=53, deg=225, dx=-0.7071, dy= 0.7071} },
	{ name="neutralcamp_evil_4",  team=TEAM_DIRE,    ctype=1, loc=Vector( 1224.0,  4176.0, 264.0), stackStart=55, stackEnd=56, stackDeg=20,  sdx= 0.3420, sdy=-0.9397 },
	{ name="neutralcamp_evil_5",  team=TEAM_DIRE,    ctype=2, loc=Vector( 1064.0,  2580.0, 264.0), stackStart=55, stackEnd=56, stackDeg=160, sdx= 0.3420, sdy= 0.9397 },
	{ name="neutralcamp_evil_6",  team=TEAM_DIRE,    ctype=1, loc=Vector( -852.0,  4940.0, 265.3), stackStart=54, stackEnd=55, stackDeg=5,   sdx= 0.0872, sdy=-0.9962 },
	{ name="neutralcamp_evil_7",  team=TEAM_DIRE,    ctype=2, loc=Vector( 7928.0,  -120.0, 256.0), stackStart=55, stackEnd=56, stackDeg=40,  sdx= 0.6428, sdy=-0.7660 },
	{ name="neutralcamp_evil_8",  team=TEAM_DIRE,    ctype=3, loc=Vector( 4352.0,    48.0, 313.0), stackStart=53, stackEnd=55, stackDeg=270, sdx=-1.0000, sdy= 0.0000 },
	{ name="neutralcamp_evil_9",  team=TEAM_DIRE,    ctype=1, loc=Vector( 3392.0, -1408.0, 264.0), stackStart=53, stackEnd=55, stackDeg=180, sdx= 0.0000, sdy= 1.0000 },
	{ name="neutralcamp_evil_11", team=TEAM_DIRE,    ctype=0, loc=Vector(-4228.1,  8140.0,  60.4), stackStart=54, stackEnd=56, stackDeg=230, sdx=-0.7660, sdy= 0.6428 },
	{ name="neutralcamp_evil_12", team=TEAM_DIRE,    ctype=1, loc=Vector( 2016.0,  7896.0, 256.0), stackStart=55, stackEnd=57, stackDeg=265, sdx=-0.9962, sdy= 0.0872 },
	{ name="neutralcamp_evil_13", team=TEAM_DIRE,    ctype=0, loc=Vector( 8429.7,  1262.8, 384.0), stackStart=55, stackEnd=56, stackDeg=275, sdx=-0.9962, sdy=-0.0872 },
	{ name="neutralcamp_evil_14", team=TEAM_DIRE,    ctype=1, loc=Vector(  336.0,  7696.0, 251.0), stackStart=55, stackEnd=56, stackDeg=345, sdx=-0.2588, sdy=-0.9659 },
	{ name="neutralcamp_evil_15", team=TEAM_DIRE,    ctype=1, loc=Vector(-2595.5,  3850.1, 310.7), stackStart=55, stackEnd=56, stackDeg=175, sdx= 0.0872, sdy= 0.9962 },
	{ name="neutralcamp_evil_20", team=TEAM_DIRE,    ctype=1, loc=Vector(-6408.0,  7816.0, 256.0), stackStart=55, stackEnd=56, stackDeg=355, sdx=-0.0872, sdy=-0.9962 },

	-- Radiant camps (14)
	{ name="neutralcamp_good_1",  team=TEAM_RADIANT, ctype=0, loc=Vector( 3978.5, -5026.5, 136.0), stackStart=55.2, stackEnd=57.0, stackDeg=95,  sdx= 0.9962, sdy=-0.0872, radiant_pull={p1=19, p1e=21, p2=49, p2e=51, deg=42, dx= 0.6691, dy=-0.7431} },
	{ name="neutralcamp_good_2",  team=TEAM_RADIANT, ctype=2, loc=Vector( 4649.3, -3698.8, 136.0), stackStart=52, stackEnd=54, stackDeg=320, sdx=-0.6428, sdy=-0.7660, radiant_pull={p1=27, p1e=29, p2=57, p2e=59, deg=65, dx= 0.9063, dy=-0.4226}, dire_pull={p1=17, p1e=21, p2=46, p2e=48, deg=90, dx= 1.0000, dy= 0.0000} },
	{ name="neutralcamp_good_4",  team=TEAM_RADIANT, ctype=1, loc=Vector(  186.0, -5197.2, 264.0), stackStart=54, stackEnd=55, stackDeg=170, sdx= 0.1736, sdy= 0.9848 },
	{ name="neutralcamp_good_5",  team=TEAM_RADIANT, ctype=2, loc=Vector(-1453.7, -3356.2, 221.1), stackStart=55, stackEnd=56, stackDeg=350, sdx=-0.1736, sdy=-0.9848 },
	{ name="neutralcamp_good_7",  team=TEAM_RADIANT, ctype=1, loc=Vector(-4012.7,   991.7, 279.0), stackStart=53, stackEnd=55, stackDeg=350, sdx=-0.1736, sdy=-0.9848 },
	{ name="neutralcamp_good_8",  team=TEAM_RADIANT, ctype=3, loc=Vector(-5024.0,   -96.0, 256.0), stackStart=52, stackEnd=54, stackDeg=120, sdx= 0.8660, sdy= 0.5000 },
	{ name="neutralcamp_good_9",  team=TEAM_RADIANT, ctype=1, loc=Vector(-1983.0, -4815.0, 264.0), stackStart=56, stackEnd=57, stackDeg=100, sdx= 0.9848, sdy= 0.1736 },
	{ name="neutralcamp_good_11", team=TEAM_RADIANT, ctype=1, loc=Vector( -720.0, -7696.0, 152.0), stackStart=55, stackEnd=57, stackDeg=30,  sdx= 0.5000, sdy=-0.8660 },
	{ name="neutralcamp_good_12", team=TEAM_RADIANT, ctype=1, loc=Vector(-2415.0, -8402.0, 150.0), stackStart=53, stackEnd=55, stackDeg=185, sdx=-0.0872, sdy= 0.9962 },
	{ name="neutralcamp_good_13", team=TEAM_RADIANT, ctype=2, loc=Vector(-8313.3,  -552.9, 320.0), stackStart=55, stackEnd=56, stackDeg=115, sdx= 0.9063, sdy= 0.4226 },
	{ name="neutralcamp_good_14", team=TEAM_RADIANT, ctype=0, loc=Vector( 4520.0, -8336.0,  24.0), stackStart=55, stackEnd=57, stackDeg=100, sdx= 0.9848, sdy= 0.1736 },
	{ name="neutralcamp_good_15", team=TEAM_RADIANT, ctype=1, loc=Vector( 1921.6, -3974.8, 384.0), stackStart=56, stackEnd=57, stackDeg=345, sdx=-0.2588, sdy=-0.9659 },
	{ name="neutralcamp_good_16", team=TEAM_RADIANT, ctype=0, loc=Vector(-8023.0, -1838.0, 264.0), stackStart=55, stackEnd=56, stackDeg=160, sdx= 0.3420, sdy= 0.9397 },
	{ name="neutralcamp_good_20", team=TEAM_RADIANT, ctype=1, loc=Vector( 6712.0, -7632.0, 280.0), stackStart=55, stackEnd=56, stackDeg=200, sdx=-0.3420, sdy= 0.9397 },
}

-- Side-lane pull map: Safelane Pos 5 stacks+pulls Small Camp (Large fallback on :27 only); Offlane Pos 4 pulls Side Large Camp.
local LANE_PULL_CAMPS = {
	[TEAM_RADIANT] = { [LANE_BOT] = { "neutralcamp_good_1", "neutralcamp_good_2" }, [LANE_TOP] = { "neutralcamp_evil_1" } },
	[TEAM_DIRE]    = { [LANE_TOP] = { "neutralcamp_evil_2", "neutralcamp_evil_1" }, [LANE_BOT] = { "neutralcamp_good_2" } },
}
local SAFELANE_SMALL_CAMP_NAME = { [TEAM_RADIANT] = "neutralcamp_good_1", [TEAM_DIRE] = "neutralcamp_evil_2" }
local NO_LANING_STACK_CAMPS = { ["neutralcamp_good_2"] = true, ["neutralcamp_evil_1"] = true }
local CAMP_BY_NAME = {}
for i = 1, #CAMPS_742 do CAMP_BY_NAME[CAMPS_742[i].name] = CAMPS_742[i] end

local BotStates, SharedCampEmptyMin, SharedCampStackClaim, SharedSmallCampStacked, SharedCampNightHealer = {}, {}, {}, {}, {}
local function IsNighttime() local t = (GetTimeOfDay ~= nil) and GetTimeOfDay() or 0.5; return t < 0.25 or t >= 0.75 end
local function HasHealerNeutral(list) for _, nc in ipairs(list or {}) do if string.find(nc:GetUnitName() or "", "high_priest", 1, true) then return true end end; return false end

local function GetBotState(bot)
	local pid = bot:GetPlayerID()
	local bs = BotStates[pid]
	if bs == nil then
		bs = {
			pid = pid, task = nil, phase = "idle", camp = nil, targetMinute = -1,
			pullStartSec = 0, pullEndSec = 0, pullDx = 0, pullDy = 0,
			aggroIssuedAt = -100, aggroIssuedGameTime = -100, pullOutAt = -100, pullFarmStartAt = -100, lastStackMin = -1, lastPullDoneAt = -100,
			lastEvalTime = -100, lastDesire = 0, lastReason = nil,
		}
		BotStates[pid] = bs
	end
	return bs
end

local function ReleaseStackClaim(bs)
	if bs ~= nil and bs.camp ~= nil then
		local claim = SharedCampStackClaim[bs.camp.name]
		if claim ~= nil and claim.pid == bs.pid then SharedCampStackClaim[bs.camp.name] = nil end
	end
end

local function IsCampClaimedByOther(campName, pid, targetMin, now)
	local claim = SharedCampStackClaim[campName]
	if claim == nil or claim.pid == pid then return false end
	if claim.targetMin ~= targetMin or (now - claim.ts) > 16.0 then
		SharedCampStackClaim[campName] = nil
		return false
	end
	return true
end

local function ClaimCampForStack(campName, pid, targetMin, now) SharedCampStackClaim[campName] = { pid = pid, targetMin = targetMin, ts = now } end

local function SyncNoFarmFlag(bot, bs) if bot ~= nil and not bot:IsNull() then bot.__luaStackPullNoFarm = (bs ~= nil and bs.task ~= nil) and DotaTime() or nil end end

local function ResetState(bs, bot)
	ReleaseStackClaim(bs)
	bs.task, bs.phase, bs.camp, bs.targetMinute, bs.aggroIssuedAt, bs.aggroIssuedGameTime, bs.pullOutAt, bs.pullFarmStartAt = nil, "idle", nil, -1, -100, -100, -100, -100
	SyncNoFarmFlag(bot, nil)
end

local function GetCampNeutrals(bot, campLoc, radius)
	local r = radius or 750
	local list = bot:GetNearbyNeutralCreeps(1600) or {}
	local out = {}
	for _, c in pairs(list) do
		if J.IsValid(c) and c:IsAlive() and J.CanBeAttacked(c)
		and c:GetTeam() == TEAM_NEUTRAL
		and not J.IsRoshan(c) and not J.IsTormentor(c)
		and GetUnitToLocationDistance(c, campLoc) <= r then
			out[#out + 1] = c
		end
	end
	return out
end

local function PickPassableRayPoint(origin, dx, dy, maxDist, minDist, extraAngles)
	local step = 90
	local angles = extraAngles or { 0.31, -0.31, 0.62, -0.62 }
	local d = maxDist
	while d >= minDist do
		local pt = Vector(origin.x + dx * d, origin.y + dy * d, origin.z)
		if IsLocationPassable(pt) then
			return pt
		end
		for i = 1, #angles do
			local ang = angles[i]
			local c, s = math.cos(ang), math.sin(ang)
			local rx = dx * c - dy * s
			local ry = dx * s + dy * c
			local alt = Vector(origin.x + rx * d, origin.y + ry * d, origin.z)
			if IsLocationPassable(alt) then
				return alt
			end
		end
		d = d - step
	end
	return Vector(origin.x + dx * minDist, origin.y + dy * minDist, origin.z)
end

local function PickStagingPoint(bot, camp, dx, dy)
	local desired = Clamp((bot:GetAttackRange() or 150) - 10, 520, 590)
	return PickPassableRayPoint(camp.loc, dx, dy, desired, 500, { 0.31, -0.31, 0.62, -0.62, 0.95, -0.95, 1.25, -1.25 })
end

local function IsBaseSafeAndFree(bot)
	if bot == nil or bot:IsNull() or not bot:IsAlive() or bot:IsIllusion() or bot:IsInvulnerable() or J.IsMeepoClone(bot) or bot:HasModifier('modifier_arc_warden_tempest_double') then return false end
	local nearEnSafe, bsCur = #J.GetEnemiesNearLoc(bot:GetLocation(), 900), BotStates[bot:GetPlayerID()]
	local inActiveExec = (bsCur ~= nil and (bsCur.phase == "aggro" or bsCur.phase == "pull_out" or bsCur.phase == "pull_farm"))
	local hasSpSustain = (bot:GetHealthRegen() >= 12) or J.HasItem(bot, 'item_lifesteal') or J.HasItem(bot, 'item_mask_of_madness') or J.HasItem(bot, 'item_satanic') or J.HasItem(bot, 'item_tranquil_boots')
	local posSp, inPullSprint = J.GetPosition(bot) or 5, (bsCur ~= nil and bsCur.phase == "pull_out")
	local minHp = (nearEnSafe == 0) and (inPullSprint and 0.20 or (inActiveExec and 0.28 or ((posSp <= 2 and not hasSpSustain) and 0.42 or 0.34))) or 0.45
	if J.GetHP(bot) < minHp then return false end
	local teamSafelane = (GetTeam() == TEAM_RADIANT) and LANE_BOT or LANE_TOP
	local secNow = DotaTime() % 60
	local safeSmallN = SAFELANE_SMALL_CAMP_NAME[GetTeam()]
	local safeSmallC = safeSmallN and CAMP_BY_NAME[safeSmallN] or nil
	local safeSmallStackedNow = (safeSmallN ~= nil and SharedSmallCampStacked[safeSmallN] ~= nil
		and (math.floor(DotaTime() / 60) - SharedSmallCampStacked[safeSmallN] <= 4))
	local inSafeWindow = (secNow >= 36.0) or (safeSmallStackedNow and secNow <= 25.0)
	local canPeelToSafeSmall = (posSp >= 4 and J.IsInLaningPhase() and bot:GetAssignedLane() == teamSafelane
		and inSafeWindow and J.GetHP(bot) >= 0.38
		and safeSmallC ~= nil and #J.GetEnemiesNearLoc(safeSmallC.loc, 750) == 0)
	if bot:WasRecentlyDamagedByTower(2.0)
	or (bot:WasRecentlyDamagedByAnyHero(2.5) and (nearEnSafe > 0 or J.GetHP(bot) < 0.42) and not canPeelToSafeSmall) then
		return false
	end

	-- Yield to all higher-priority macro & combat commitments
	if Strategy.GetTormentorLockLevel() ~= "none"
	or Strategy.IsRoshanCommitted()
	or Strategy.ShouldJoinPushCampaign(bot)
	or Strategy.IsAssignedDefender(bot)
	or Strategy.IsInGankSquad(bot) then
		return false
	end

	local mode, modeDesire = bot:GetActiveMode(), bot:GetActiveModeDesire()
	local canBreakCasualPoke = (mode == BOT_MODE_ATTACK and modeDesire < 0.85 and canPeelToSafeSmall and J.GetHP(bot) >= 0.52)
	if canBreakCasualPoke then
		for _, e in pairs(J.GetEnemiesNearLoc(bot:GetLocation(), 950)) do
			if J.IsValidHero(e) and J.GetHP(e) < 0.38 then canBreakCasualPoke = false; break end
		end
	end
	if (J.IsRetreating(bot) and modeDesire > 0.65)
	or (J.IsDefending(bot) and modeDesire >= 0.72)
	or J.IsDoingRoshan(bot)
	or J.IsDoingTormentor(bot)
	or (mode == BOT_MODE_ATTACK and not canBreakCasualPoke)
	or mode == BOT_MODE_GANK
	or mode == BOT_MODE_TEAM_ROAM
	or mode == BOT_MODE_DEFEND_ALLY then
		return false
	end

	local team = GetTeam()
	local anc = GetAncient(team)
	if J.Utils.CountEnemyHeroesOnHighGround(team) >= 1
	or (anc ~= nil and J.Utils.CountEnemyHeroesNear(anc:GetLocation(), 2800) >= 1) then
		return false
	end

	return true
end

local function IsAnyAllyActivelyFarmingCamp(bot, campLoc)
	for i = 1, 5 do
		local m = GetTeamMember(i)
		if m ~= nil and not m:IsNull() and m ~= bot and m:IsAlive() and not m:IsIllusion()
		and GetUnitToLocationDistance(m, campLoc) <= 680 and (not m:IsBot() or J.IsCore(m) or J.IsFarming(m)) then
			return true
		end
	end
	return false
end

local function WrapMod60(delta) return ((delta % 60) + 60) % 60 end
local function IsPullWindowMissed(sec, pullEndSec) local a = WrapMod60(sec - pullEndSec); return a > 4.0 and a < 20.0 end
local function GetNextPullWindow(pullInfo, sec)
	local bestW, bestWait = { s = pullInfo.p1, e = pullInfo.p1e }, 999
	for _, w in ipairs({ bestW, { s = pullInfo.p2, e = pullInfo.p2e } }) do
		if WrapMod60(sec - (w.s - 0.8)) <= WrapMod60(w.e - w.s) + 3.8 then return w, 0 end
		local wait = WrapMod60(w.s - sec)
		if wait < bestWait then bestWait, bestW = wait, w end
	end
	return bestW, bestWait
end

local function IsSmallCampStackedVis(visNeuts)
	if visNeuts == nil then return false end
	if #visNeuts >= 5 then return true end
	if #visNeuts == 4 then
		local maxHp = 0
		for _, nc in ipairs(visNeuts) do maxHp = maxHp + math.max(nc:GetMaxHealth() or 0, nc:GetHealth() or 0) end
		return maxHp >= 1450
	end
	return false
end

local function HasSafelaneCorePresent(bot, lane)
	local lf, ownT1 = GetLaneFrontLocation(GetTeam(), lane, 0), GetTower(GetTeam(), (lane == LANE_TOP) and TOWER_TOP_1 or TOWER_BOT_1)
	for i = 1, 5 do
		local m = GetTeamMember(i)
		if m ~= nil and not m:IsNull() and m ~= bot and m:IsAlive() and not m:IsIllusion()
		and J.GetPosition(m) <= 3 and m:GetAssignedLane() == lane and m:DistanceFromFountain() > 1500 then
			if (lf ~= nil and GetUnitToLocationDistance(m, lf) <= 2600)
			or (ownT1 ~= nil and not ownT1:IsNull() and GetUnitToUnitDistance(m, ownT1) <= 2400) then return true end
		end
	end
	return false
end

local function EvaluateLanePull(bot, bs)
	if J.GetPosition(bot) < 4 then
		return 0
	end
	local now = DotaTime()
	local maxPullTime = J.IsModeTurbo() and (7.5 * 60) or (10.0 * 60)
	if now < 70 or now > maxPullTime or not J.IsInLaningPhase() then
		return 0
	end

	local team = GetTeam()
	local lane = bot:GetAssignedLane()
	local teamLanes = LANE_PULL_CAMPS[team]
	local campNames = teamLanes and teamLanes[lane] or nil
	if campNames == nil then return 0 end
	local curMin, sec = math.floor(now / 60), now % 60

	-- Active Pos 5 pull_farm: own the pulled Safelane Small Camp — last-hit neutrals, deny <50% allied creeps so
	-- both waves die together cleanly, and finish leftover neutrals so the camp respawns fresh on :00!
	if bs.task == "pull" and bs.phase == "pull_farm" and bs.camp ~= nil then
		local enNearF, alNearF, coreDying, ownT1F = J.GetEnemiesNearLoc(bot:GetLocation(), bot:WasRecentlyDamagedByAnyHero(2.0) and 900 or 640), J.GetAlliesNearLoc(bot:GetLocation(), 1000), false, GetTower(team, (lane == LANE_TOP) and TOWER_TOP_1 or TOWER_BOT_1)
		local neutsF, sumNeutHpF, minNeutHpF, allyInCampF = GetCampNeutrals(bot, bs.camp.loc, 950), 0, 9999, 0
		for _, nc in ipairs(neutsF) do local h = nc:GetHealth() or 0; sumNeutHpF = sumNeutHpF + h; if h > 0 and h < minNeutHpF then minNeutHpF = h end end
		for i = 1, 5 do
			local m = GetTeamMember(i)
			if m ~= nil and not m:IsNull() and m ~= bot and m:IsAlive() and not m:IsIllusion() and J.GetPosition(m) <= 3 and m:GetAssignedLane() == lane and GetUnitToUnitDistance(bot, m) <= 2200 then
				local underOwnT1 = m:HasModifier('modifier_tower_aura_bonus') or (J.IsValidBuilding(ownT1F) and GetUnitToUnitDistance(m, ownT1F) <= 750)
				local critT1 = underOwnT1 and ((J.GetHP(m) < 0.28 and m:WasRecentlyDamagedByAnyHero(2.0) and #J.GetEnemiesNearLoc(m:GetLocation(), 580) >= 1) or (J.GetHP(m) < 0.42 and minNeutHpF > 115 and m:WasRecentlyDamagedByAnyHero(2.5) and #J.GetEnemiesNearLoc(m:GetLocation(), 480) >= 1))
				local critOut = (not underOwnT1) and J.GetHP(m) < 0.36 and #J.GetEnemiesNearLoc(m:GetLocation(), 600) >= 1 and (m:WasRecentlyDamagedByAnyHero(2.5) or minNeutHpF > 115)
				if critT1 or critOut then coreDying = true; break end
			end
		end
		for _, lc in ipairs(bot:GetNearbyLaneCreeps(1400, false) or {}) do
			if J.IsValid(lc) and lc:IsAlive() and GetUnitToLocationDistance(lc, bs.camp.loc) <= 1050 then allyInCampF = allyInCampF + 1 end
		end
		local emptyVis = (#neutsF == 0 and GetUnitToLocationDistance(bot, bs.camp.loc) <= 750 and IsLocationVisible(bs.camp.loc))
		if emptyVis then SharedCampEmptyMin[bs.camp.name] = curMin; SharedSmallCampStacked[bs.camp.name] = nil; SharedCampNightHealer[bs.camp.name] = nil end
		local needClearSpawnBox = (emptyVis and sec >= 54.0 and GetUnitToLocationDistance(bot, bs.camp.loc) <= 740)
		local handoffToStack = (sec >= 52.5 and #neutsF > 0 and allyInCampF == 0 and sumNeutHpF > 650)
		local noTankDanger = (allyInCampF == 0 and #neutsF > 0 and sumNeutHpF > 260 and ((#neutsF >= 2 and J.GetHP(bot) < 0.56) or (minNeutHpF > 180 and J.GetHP(bot) < 0.44)))
		local lateAbortF = (allyInCampF == 0 and sec >= 57.5 and #neutsF > 0 and (#neutsF >= 2 or sumNeutHpF > 180 or sec >= 59.1))
		local maxFarmSec = (allyInCampF >= 1) and 52.0 or 35.0
		if (emptyVis and not needClearSpawnBox) or (now - bs.pullFarmStartAt > maxFarmSec) or handoffToStack or lateAbortF or coreDying or noTankDanger or J.GetHP(bot) < 0.34 or (#enNearF >= 1 and #alNearF <= #enNearF) then bs.lastPullDoneAt = now; ResetState(bs); return 0 end
		return 0.90
	end
	if bs.task == "pull" and bs.phase == "pull_out" then
		if now - bs.pullOutAt > 8.5 then bs.lastPullDoneAt = now; ResetState(bs); return 0 end
		local nearEn, nearAl = J.GetEnemiesNearLoc(bot:GetLocation(), 950), J.GetAlliesNearLoc(bot:GetLocation(), 950)
		if #nearEn >= 2 or (bs.camp ~= nil and bs.camp.ctype == 2 and #nearEn >= 1 and #nearAl <= #nearEn) then ResetState(bs); return 0 end
		return 0.85
	end

	local isSafelane = (team == TEAM_RADIANT and lane == LANE_BOT) or (team == TEAM_DIRE and lane == LANE_TOP)
	if bs.task == "pull" and bs.phase ~= "pull_out" and bs.phase ~= "pull_farm" and IsPullWindowMissed(sec, bs.pullEndSec) then ResetState(bs); return 0 end
	if now - bs.lastPullDoneAt < 24.0 then return 0 end
	local safeSmallPre = isSafelane and CAMP_BY_NAME[SAFELANE_SMALL_CAMP_NAME[team]] or nil
	local campClearPre = (safeSmallPre ~= nil and #J.GetEnemiesNearLoc(safeSmallPre.loc, 750) == 0)
	if J.GetHP(bot) < ((#J.GetEnemiesNearLoc(bot:GetLocation(), 950) == 0) and 0.36 or (campClearPre and 0.42 or 0.50)) then return 0 end
	if Strategy.IsOnlyAllyHoldingLane(bot, lane) and not (isSafelane and HasSafelaneCorePresent(bot, lane)) then return 0 end

	-- Safelane Pos 5 unconditional 2-minute double-stack -> full-wave-deny cadence; Offlane Pos 4 stays equilibrium-gated.
	local frontAmt = GetLaneFrontAmount(team, lane, false) or 0.5
	local enFrontLoc = GetLaneFrontLocation(GetOpposingTeam(), lane, 0)
	local enFrontInfo = (enFrontLoc ~= nil) and GetAmountAlongLane(lane, enFrontLoc) or nil
	local eqAmt = (enFrontInfo ~= nil and type(enFrontInfo.amount) == "number") and math.max(frontAmt, enFrontInfo.amount) or frontAmt

	local safeSmallName = isSafelane and SAFELANE_SMALL_CAMP_NAME[team] or nil
	local safeSmallCamp = safeSmallName and CAMP_BY_NAME[safeSmallName] or nil
	local safeSmallUnstacked = false
	local safeSmallStackedReady = false
	if isSafelane and safeSmallCamp ~= nil and SharedCampEmptyMin[safeSmallName] ~= curMin then
		local dSmall = GetUnitToLocationDistance(bot, safeSmallCamp.loc)
		local visNeuts = (dSmall <= 950 and IsLocationVisible(safeSmallCamp.loc)) and GetCampNeutrals(bot, safeSmallCamp.loc, 750) or nil
		local visN = visNeuts and #visNeuts or nil
		local visStacked = IsSmallCampStackedVis(visNeuts)
		local visConfirmedLow = (visN ~= nil and visN >= 1 and not visStacked and dSmall <= 535)
		if not IsNighttime() then SharedCampNightHealer[safeSmallName] = nil end
		if visN ~= nil then
			if visStacked then SharedSmallCampStacked[safeSmallName] = curMin; SharedCampNightHealer[safeSmallName] = nil
			elseif visConfirmedLow then
				SharedSmallCampStacked[safeSmallName] = nil
				if IsNighttime() and bs.lastStackMin >= curMin and HasHealerNeutral(visNeuts) then SharedCampNightHealer[safeSmallName] = true end
				if bs.lastStackMin >= curMin then bs.lastStackMin = -1 end
				if visN >= 1 and visN <= 2 and sec < 34.0 and J.GetHP(bot) >= 0.56 and #J.GetEnemiesNearLoc(safeSmallCamp.loc, 950) == 0 then
					local remHp = 0
					for _, nc in ipairs(visNeuts) do remHp = remHp + (nc:GetHealth() or 0) end
					if remHp <= ((HasHealerNeutral(visNeuts) and J.GetHP(bot) >= 0.72 and #J.GetEnemiesNearLoc(safeSmallCamp.loc, 1550) == 0) and 650 or 420) then
						bs.task, bs.phase, bs.camp, bs.pullFarmStartAt = "pull", "pull_farm", safeSmallCamp, now
						return 0.90
					end
				end
			end
		end
		local memStacked = (SharedSmallCampStacked[safeSmallName] ~= nil and curMin - SharedSmallCampStacked[safeSmallName] <= 4)
		local nightHealerClear = IsNighttime() and (SharedCampNightHealer[safeSmallName] == true) and sec < 34.0 and eqAmt >= 0.42
		safeSmallStackedReady = visStacked or ((not visConfirmedLow) and memStacked)
		safeSmallUnstacked = (not safeSmallStackedReady) and (not nightHealerClear) and (visConfirmedLow or bs.lastStackMin < curMin)
		if safeSmallUnstacked then
			if bs.task == "pull" and bs.camp == safeSmallCamp and bs.phase ~= "pull_out" and bs.phase ~= "pull_farm" then
				ResetState(bs)
			end
			if ((sec >= 36.0 and sec <= 58.5) or (bs.task == "stack" and bs.camp == safeSmallCamp)) then
				return 0
			end
		end
	end

	local wavePushed = Strategy.IsLanePushedToEnemyTower(lane, 2800)
		or (isSafelane and (safeSmallStackedReady or eqAmt >= 0.37))
		or ((not isSafelane) and eqAmt >= 0.44)
	if not wavePushed then return 0 end

	-- Never pull allied wave away when enemies + creeps/siege catapult are actively sieging our T1!
	local ownT1 = GetTower(team, (lane == LANE_TOP) and TOWER_TOP_1 or TOWER_BOT_1)
	if ownT1 ~= nil and not ownT1:IsNull() and ownT1:IsAlive() then
		local t1Loc, enAtT1 = ownT1:GetLocation(), #J.GetEnemiesNearLoc(ownT1:GetLocation(), 1100)
		if enAtT1 >= 1 then
			local enCrAtT1, hasSiegeAtT1 = 0, false
			for _, c in ipairs(GetUnitList(UNIT_LIST_ENEMY_CREEPS) or {}) do
				if J.IsValid(c) and c:IsAlive() and GetUnitToLocationDistance(c, t1Loc) <= 1050 then
					enCrAtT1 = enCrAtT1 + 1
					if string.find(c:GetUnitName() or "", "siege", 1, true) then hasSiegeAtT1 = true end
				end
			end
			if hasSiegeAtT1 or (enCrAtT1 >= 3 and ((ownT1:GetHealth() / math.max(1, ownT1:GetMaxHealth())) < 0.85 or enAtT1 >= 2)) then return 0 end
		end
	end

	-- Do not abandon a critically low-HP lane core actively under direct attack; when Small Camp is ALREADY double-stacked,
	-- only abort if the core is critically dying (<30% HP & actively taking hero damage) since pulling brings the wave safely back to T1!
	for i = 1, 5 do
		local m = GetTeamMember(i)
		if m ~= nil and not m:IsNull() and m ~= bot and m:IsAlive() and not m:IsIllusion()
		and J.GetPosition(m) <= 3 and m:GetAssignedLane() == lane and GetUnitToUnitDistance(bot, m) <= 2200
		and ((safeSmallStackedReady and J.GetHP(m) < 0.30 and m:WasRecentlyDamagedByAnyHero(2.0) and #J.GetEnemiesNearLoc(m:GetLocation(), 550) >= 1)
			or ((not safeSmallStackedReady) and J.GetHP(m) < 0.44 and #J.GetEnemiesNearLoc(m:GetLocation(), 600) >= 1 and (m:WasRecentlyDamagedByAnyHero(2.5) or not m:HasModifier('modifier_tower_aura_bonus')))) then return 0 end
	end

	local ms = math.max(270, bot:GetCurrentMovementSpeed() or 300)
	local bestCamp, bestPullInfo, bestWin = nil, nil, nil
	local bestScore = 999

	for i = 1, #campNames do
		local camp = CAMP_BY_NAME[campNames[i]]
		local pullInfo = camp and ((team == TEAM_RADIANT) and camp.radiant_pull or camp.dire_pull) or nil
		if camp ~= nil and pullInfo ~= nil and SharedCampEmptyMin[camp.name] ~= curMin then
			local distToCamp = GetUnitToLocationDistance(bot, camp.loc)
			local maxDist = (camp.ctype == 0) and 3200 or 2600
			if distToCamp <= maxDist then
				local isSideLarge = (camp.ctype == 2)
				local deferToStackSmall = false
				if camp.ctype == 0 and safeSmallUnstacked then
					deferToStackSmall = true
				elseif isSideLarge and isSafelane and ((SharedCampEmptyMin[safeSmallName] ~= curMin and not SharedCampNightHealer[safeSmallName]) or not Strategy.IsLanePushedToEnemyTower(lane, 2400) or #J.GetEnemiesNearLoc(camp.loc, 1200) > 0) then
					deferToStackSmall = true
				end
				local scanRad = isSideLarge and 820 or 760
				local enemiesCamp = J.GetEnemiesNearLoc(camp.loc, scanRad)
				local alliesCamp = J.GetAlliesNearLoc(camp.loc, 1050)
				local campSafe = (not deferToStackSmall) and (not isSideLarge or J.GetHP(bot) >= (#enemiesCamp == 0 and 0.42 or 0.62))
					and (#enemiesCamp == 0 or (isSideLarge and #alliesCamp > #enemiesCamp) or ((not isSideLarge) and #alliesCamp >= #enemiesCamp))
					and not IsAnyAllyActivelyFarmingCamp(bot, camp.loc)
				if campSafe and distToCamp <= 260 and IsLocationVisible(camp.loc) then
					if #GetCampNeutrals(bot, camp.loc, 700) == 0 then
						SharedCampEmptyMin[camp.name] = curMin
						campSafe = false
					end
				end

				if campSafe then
					local win, waitSec = GetNextPullWindow(pullInfo, sec)
					-- Safelane Pos 5 MUST NEVER pull Side Large Camp on :57..:59; Offlane Pos 4 never starts late Side Large pull past :50.5 (would stack for enemy!)
					if (isSafelane and isSideLarge and win.s >= 55) or (isSideLarge and bs.task ~= "pull" and sec >= 50.5 and sec <= 59.5) then
						win = nil
					end
					if win ~= nil then
						local travelSec = math.max(0, distToCamp - 250) / ms
						local reachable = false
						if waitSec == 0 then
							local remSec = WrapMod60((win.e + 3.5) - sec)
							reachable = (remSec <= 9.0 and travelSec <= remSec)
						else
							local leadBudget = (camp.ctype == 0 and safeSmallStackedReady) and ((distToCamp <= 1600 and sec <= 22.0) and 21.5 or math.min(20.0, travelSec + 9.0)) or math.min(17.5, travelSec + 6.5)
							reachable = (waitSec <= leadBudget)
						end
						if reachable then
							local score = waitSec + ((camp.ctype == 0) and -2.0 or 0.0) + (distToCamp * 0.0005)
							if bs.task == "pull" and bs.camp == camp then score = score - 3.5 end
							if score < bestScore then
								bestScore, bestCamp, bestPullInfo, bestWin = score, camp, pullInfo, win
							end
						end
					end
				end
			end
		end
	end

	if bestCamp == nil then
		return 0
	end

	if bs.task ~= "pull" or bs.camp ~= bestCamp then
		bs.task, bs.phase, bs.camp, bs.aggroIssuedAt, bs.aggroIssuedGameTime, bs.pullOutAt, bs.pullFarmStartAt = "pull", "approach", bestCamp, -100, -100, -100, -100
	end
	bs.pullStartSec, bs.pullEndSec, bs.pullDx, bs.pullDy = bestWin.s, bestWin.e, bestPullInfo.dx, bestPullInfo.dy
	if bestCamp.ctype == 0 and safeSmallStackedReady then
		return (bs.phase == "aggro") and 0.88 or 0.84
	end
	return (bs.phase == "aggro") and 0.85 or 0.80
end

local function ShouldSkipCampForStacking(bot, camp, dist, sec, curMin, bs)
	local nightNow = IsNighttime()
	if not nightNow then SharedCampNightHealer[camp.name] = nil
	elseif camp.ctype == 0 and SharedCampNightHealer[camp.name] then return true, nil end
	if dist <= 650 and IsLocationVisible(camp.loc) then
		local neutrals = GetCampNeutrals(bot, camp.loc, 950)
		if #neutrals == 0 then
			if dist <= 260 then SharedCampEmptyMin[camp.name] = curMin; SharedCampNightHealer[camp.name] = nil; return true, neutrals end
			return false, nil
		end
		if camp.ctype == 0 and IsSmallCampStackedVis(neutrals) then
			SharedSmallCampStacked[camp.name] = curMin; SharedCampNightHealer[camp.name] = nil; return true, neutrals
		end
		if nightNow and camp.ctype == 0 and bs ~= nil and bs.lastStackMin >= curMin - 1 and HasHealerNeutral(neutrals) then
			SharedCampNightHealer[camp.name] = true; return true, neutrals
		end
		local totalHP = 0
		for _, nc in ipairs(neutrals) do totalHP = totalHP + (nc:GetHealth() or 0) end
		if camp.ctype ~= 0 and totalHP <= 260 and sec < camp.stackStart then return true, neutrals end
		return false, neutrals
	end
	return false, nil
end

local function EvaluateJungleStack(bot, bs)
	local now = DotaTime()
	if now < 60 then return 0 end
	local curMin, sec, team, myPos, pid = math.floor(now / 60), now % 60, GetTeam(), J.GetPosition(bot), bot:GetPlayerID()
	local bCore = (myPos <= 3)
	local isDownHeroes = Strategy.IsTeamDownHeroes and Strategy.IsTeamDownHeroes() or false
	local isLosingMid = (myPos == 2) and J.IsInLaningPhase() and now >= (J.IsModeTurbo() and 2.5 * 60 or 4 * 60) and (Strategy.IsMidLosingLane and Strategy.IsMidLosingLane() or false)

	if bs.task == "stack" and bs.phase == "pull_out" and bs.camp ~= nil then
		local timelyPullOut = (bs.pullOutAt > 0 and bs.pullOutAt <= bs.targetMinute * 60 - 0.7)
		if bs.camp.ctype == 0 and timelyPullOut and now >= bs.targetMinute * 60 + 0.05 then
			SharedSmallCampStacked[bs.camp.name] = bs.targetMinute
		end
		local finishAt = bs.targetMinute * 60 + 1.3
		if now >= finishAt or now - bs.pullOutAt > 10.5 then
			if bs.camp.ctype == 0 and timelyPullOut and now >= bs.targetMinute * 60 - 0.1 then SharedSmallCampStacked[bs.camp.name] = bs.targetMinute end
			bs.lastStackMin = bs.targetMinute
			ResetState(bs)
			return 0
		end
		if #J.GetEnemiesNearLoc(bot:GetLocation(), 650) > 0 then
			if bs.camp.ctype == 0 and timelyPullOut and now >= bs.targetMinute * 60 - 1.2 then SharedSmallCampStacked[bs.camp.name] = bs.targetMinute end
			ResetState(bs)
			return 0
		end
		ClaimCampForStack(bs.camp.name, pid, bs.targetMinute, now)
		return (bs.camp.ctype == 0 and J.IsInLaningPhase()) and 0.90 or 0.88
	end

	-- Earliest wake-up: safelane small-camp double-stack / support triangle stack at :41.5,
	-- down-hero supports at :42, losing Mid at :47.5, cores at :48.0 (fast clearers self-stack at :51+)
	local safelaneTeam = (team == TEAM_RADIANT) and LANE_BOT or LANE_TOP
	local safeSmallEarlyName = SAFELANE_SMALL_CAMP_NAME[team]
	local isSafelaneSupEarly = (not bCore) and J.IsInLaningPhase() and (bot:GetAssignedLane() == safelaneTeam)
	local isMidGameSupStack = (not bCore) and (not isSafelaneSupEarly) and now >= (J.IsModeTurbo() and 3.5 * 60 or 6.0 * 60)
	local wakeSec = isSafelaneSupEarly and 36.0 or ((isMidGameSupStack or (not bCore and isDownHeroes and now >= 5 * 60)) and 41.5
		or (isLosingMid and 47.5 or (bCore and 48.0 or 44.5)))
	if sec < wakeSec then
		return 0
	end

	local nextMin = curMin + 1
	if bs.lastStackMin == nextMin then
		return 0
	end

	-- Healthy Safelane Pos 5 peeling back to our own safe Small Camp is allowed to step away from lane enemies!
	local safeSmallObj = CAMP_BY_NAME[safeSmallEarlyName]
	if #J.GetEnemiesNearLoc(bot:GetLocation(), 420) > 0 and not (isSafelaneSupEarly and J.GetHP(bot) >= 0.38 and safeSmallObj ~= nil and #J.GetEnemiesNearLoc(safeSmallObj.loc, 750) == 0) then return 0 end

	-- During laning, never leave lane empty just to pass-by stack (still allows self-stacking).
	local bOnlyLaner = J.IsInLaningPhase() and Strategy.IsOnlyAllyHoldingLane(bot, bot:GetAssignedLane())

	local ms = math.max(270, bot:GetCurrentMovementSpeed() or 300)
	local atkRange = math.min(500, math.max(150, bot:GetAttackRange() or 150))
	local isRanged = (bot:GetAttackRange() or 150) > 300
	local leadTime = isRanged and 0.55 or 0.30

	-- Never hijack Safelane Pos 5 when Small Camp is double-stacked; clear stale memory if live <=535u sees unstacked creeps.
	if isSafelaneSupEarly and safeSmallEarlyName ~= nil and SharedSmallCampStacked[safeSmallEarlyName] ~= nil
	and (curMin - SharedSmallCampStacked[safeSmallEarlyName] <= 4) and SharedCampEmptyMin[safeSmallEarlyName] ~= curMin then
		local visNeuts5 = (safeSmallObj ~= nil and GetUnitToLocationDistance(bot, safeSmallObj.loc) <= 535 and IsLocationVisible(safeSmallObj.loc)) and GetCampNeutrals(bot, safeSmallObj.loc, 750) or nil
		if visNeuts5 ~= nil and #visNeuts5 >= 1 and not IsSmallCampStackedVis(visNeuts5) then
			SharedSmallCampStacked[safeSmallEarlyName] = nil
		else
			if bs.task == "stack" and bs.camp ~= nil and bs.camp.name ~= safeSmallEarlyName then ResetState(bs) end
			return 0
		end
	end

	-- If already committed to stacking a specific camp, revalidate it first
	if bs.task == "stack" and bs.camp ~= nil and bs.targetMinute == nextMin then
		local camp = bs.camp
		if SharedCampEmptyMin[camp.name] == curMin or IsCampClaimedByOther(camp.name, pid, nextMin, now) or sec > camp.stackEnd + 1.2 then
			ResetState(bs); return 0
		end
		local isSafeSmallCommit = isSafelaneSupEarly and (camp.name == safeSmallEarlyName)
		local dist = GetUnitToLocationDistance(bot, camp.loc)
		local campEnC, botEnC = J.GetEnemiesNearLoc(camp.loc, (camp.ctype == 0 and J.IsInLaningPhase()) and 700 or 900), J.GetEnemiesNearLoc(bot:GetLocation(), 620)
		if #campEnC > 0 or (dist <= 750 and #botEnC > 0 and #J.GetAlliesNearLoc(bot:GetLocation(), 850) <= #botEnC) then
			ResetState(bs); return 0
		end
		if dist <= (isSafeSmallCommit and 3600 or 1850) then
			local skip, neutralsC = ShouldSkipCampForStacking(bot, camp, dist, sec, curMin, bs)
			if isSafeSmallCommit and IsSmallCampStackedVis(neutralsC) then
				SharedSmallCampStacked[camp.name] = curMin; ResetState(bs); return 0
			end
			if skip then ResetState(bs); return 0 end
			ClaimCampForStack(camp.name, pid, nextMin, now)
			return isSafeSmallCommit and 0.90 or ((bs.phase == "aggro") and 0.88 or 0.82)
		end
		ResetState(bs)
	end

	-- Profile A: Active-Camp Self-Stack (Pos 1-5; never stack side-lane Large Camps in laning)
	local inLaning = J.IsInLaningPhase()
	local safelane = (team == TEAM_RADIANT) and LANE_BOT or LANE_TOP
	local safeSmallName = SAFELANE_SMALL_CAMP_NAME[team]
	local isSafelaneSup = (not bCore) and inLaning and (bot:GetAssignedLane() == safelane)
	local safeSmallPriorityOnly = isSafelaneSup and safeSmallName ~= nil
	for i = 1, #CAMPS_742 do
		local camp = CAMPS_742[i]
		if not (inLaning and NO_LANING_STACK_CAMPS[camp.name])
		and not (safeSmallPriorityOnly and camp.name ~= safeSmallName)
		and SharedCampEmptyMin[camp.name] ~= curMin
		and not IsCampClaimedByOther(camp.name, pid, nextMin, now) then
			local dist = GetUnitToLocationDistance(bot, camp.loc)
			if dist <= 680 then
				local safeRadius = (camp.team == team) and ((camp.ctype == 0 and inLaning) and 680 or 1050) or 1500
				if #J.GetEnemiesNearLoc(camp.loc, safeRadius) == 0 then
					local skip, neutrals = ShouldSkipCampForStacking(bot, camp, dist, sec, curMin, bs)
					if not skip and neutrals ~= nil and #neutrals > 0 then
						local extraLead = (camp.ctype >= 2) and 0.25 or 0.15
						local selfTrigger = camp.stackStart - leadTime - extraLead
						if sec >= selfTrigger and sec <= camp.stackEnd + 0.4 then
							bs.task, bs.phase, bs.camp, bs.targetMinute = "stack", "aggro", camp, nextMin
							bs.pullDx, bs.pullDy, bs.aggroIssuedAt, bs.pullOutAt = camp.sdx, camp.sdy, -100, -100
							ClaimCampForStack(camp.name, pid, nextMin, now)
							return 0.88
						end
					end
				end
			end
		end
	end

	-- Profile B: Passing-By Allied Camp Stack (Safelane Pos 5 still double-stacks when Pos 1 is alive in lane/at T1 healing!)
	if bOnlyLaner and not (isSafelaneSup and HasSafelaneCorePresent(bot, bot:GetAssignedLane()))
	and not (isLosingMid and #(bot:GetNearbyLaneCreeps(1100, true) or {}) == 0) then
		return 0
	end
	-- Cores only detour for passing-by stacks outside early laning (or past 6m, or losing Mid past 4m)
	if bCore and J.IsInLaningPhase() and now < 6 * 60 and not isLosingMid then
		return 0
	end

	local downSupStack = (not bCore) and isDownHeroes and now >= 5 * 60
	local midSupAncientStack = (not bCore) and (not isSafelaneSup) and now >= (J.IsModeTurbo() and 3.5 * 60 or 6.0 * 60) and now <= (J.IsModeTurbo() and 18 * 60 or 32 * 60)
	local maxScanDist = isLosingMid and 1400 or (bCore and 1100 or ((downSupStack or midSupAncientStack) and 1850 or 1250))
	local bestCamp, bestIsOwnSafeSmall = nil, false
	local bestScore = 99999
	for i = 1, #CAMPS_742 do
		local camp = CAMPS_742[i]
		local isOwnSafeSmall = isSafelaneSup and (camp.name == safeSmallName)
		local campMaxDist = isOwnSafeSmall and 3600 or maxScanDist
		if camp.team == team
		and not (inLaning and NO_LANING_STACK_CAMPS[camp.name])
		and not (safeSmallPriorityOnly and not isOwnSafeSmall)
		and SharedCampEmptyMin[camp.name] ~= curMin
		and not IsCampClaimedByOther(camp.name, pid, nextMin, now)
		and not IsAnyAllyActivelyFarmingCamp(bot, camp.loc) then
			local dist = GetUnitToLocationDistance(bot, camp.loc)
			if dist <= campMaxDist then
				local score = dist - (isOwnSafeSmall and 900 or 0)
				if midSupAncientStack and camp.ctype >= 2 then
					score = score - ((camp.ctype == 3) and 550 or 320)
				end
				if downSupStack then
					for mIdx = 1, 5 do
						local ally = GetTeamMember(mIdx)
						if ally ~= nil and not ally:IsNull() and ally:IsAlive() and not ally:IsIllusion()
						and J.GetPosition(ally) <= 3 and GetUnitToLocationDistance(ally, camp.loc) <= 2400 then
							score = score - 420
							break
						end
					end
				end
				if score < bestScore then
					local travelSec = math.max(0, dist - atkRange) / ms
					local waitBudgetOK = (not bCore) or isLosingMid or ((camp.stackStart - leadTime - sec) <= travelSec + 4.0)
					if waitBudgetOK and (sec + travelSec <= camp.stackEnd - 0.25) then
						local skip, neutrals = ShouldSkipCampForStacking(bot, camp, dist, sec, curMin, bs)
						if not skip and isOwnSafeSmall and IsSmallCampStackedVis(neutrals) then
							SharedSmallCampStacked[camp.name] = curMin
							return 0
						end
						if not skip then
							bestScore, bestCamp, bestIsOwnSafeSmall = score, camp, isOwnSafeSmall
						end
					end
				end
			end
		end
	end

	if bestCamp == nil then return 0 end

	bs.task, bs.phase, bs.camp, bs.targetMinute = "stack", "approach", bestCamp, nextMin
	bs.pullDx, bs.pullDy, bs.aggroIssuedAt, bs.pullOutAt = bestCamp.sdx, bestCamp.sdy, -100, -100
	ClaimCampForStack(bestCamp.name, pid, nextMin, now)
	return bestIsOwnSafeSmall and 0.90 or (downSupStack and 0.86 or 0.82)
end

function SP.GetCampTable() return CAMPS_742 end
function SP.HasActiveTask(bot)
	if bot == nil or bot:IsNull() then return false end
	local bs = BotStates[bot:GetPlayerID()]
	return bs ~= nil and bs.task ~= nil and bs.camp ~= nil
end

function SP.GetDesire(bot)
	local now = DotaTime()
	if not IsBaseSafeAndFree(bot) then
		local bs = (bot ~= nil and not bot:IsNull()) and BotStates[bot:GetPlayerID()] or nil
		if bs ~= nil then ResetState(bs, bot); bs.lastEvalTime, bs.lastDesire, bs.lastReason = now, BOT_MODE_DESIRE_NONE, nil end
		return BOT_MODE_DESIRE_NONE, nil
	end
	local bs = GetBotState(bot)
	if bs.lastEvalTime == now and bs.lastDesire ~= nil then SyncNoFarmFlag(bot, bs); return bs.lastDesire, bs.lastReason end
	local pullDesire = EvaluateLanePull(bot, bs)
	if pullDesire > 0 then
		local reason = (bs.camp ~= nil and bs.camp.ctype == 0) and "safelane_small_pull" or "sidelane_large_pull"
		bs.lastEvalTime, bs.lastDesire, bs.lastReason = now, pullDesire, reason; SyncNoFarmFlag(bot, bs)
		return pullDesire, reason
	end
	local stackDesire = EvaluateJungleStack(bot, bs)
	if stackDesire > 0 then
		local reason = (J.GetPosition(bot) <= 3) and "core_jungle_stack" or "support_jungle_stack"
		bs.lastEvalTime, bs.lastDesire, bs.lastReason = now, stackDesire, reason; SyncNoFarmFlag(bot, bs)
		return stackDesire, reason
	end
	if bs.task ~= nil then ResetState(bs, bot) else SyncNoFarmFlag(bot, nil) end
	bs.lastEvalTime, bs.lastDesire, bs.lastReason = now, BOT_MODE_DESIRE_NONE, nil
	return BOT_MODE_DESIRE_NONE, nil
end

function SP.ShouldYieldToStackPull(bot)
	if bot == nil or bot:IsNull() or not bot:IsAlive() then return false end
	if (SP.GetDesire(bot) or 0) > 0 then return true end
	if J.IsInLaningPhase() and J.GetPosition(bot) >= 4 then
		local team = GetTeam()
		local safeSmallN = SAFELANE_SMALL_CAMP_NAME[team]
		local now = DotaTime()
		local curMin, sec = math.floor(now / 60), now % 60
		if bot:GetAssignedLane() == ((team == TEAM_RADIANT) and LANE_BOT or LANE_TOP) and safeSmallN ~= nil and SharedCampEmptyMin[safeSmallN] ~= curMin then
			local stacked = SharedSmallCampStacked[safeSmallN] ~= nil and (curMin - SharedSmallCampStacked[safeSmallN] <= 4)
			local nightUnstackable = (not stacked) and IsNighttime() and SharedCampNightHealer[safeSmallN] == true
			if (stacked and (sec <= 24.0 or sec >= 45.5)) or ((not stacked) and (not nightUnstackable) and now >= 70 and sec >= 36.0 and J.GetHP(bot) >= 0.36) then return true end
		end
	end
	return false
end
function SP.OnEnd(bot)
	if bot == nil or bot:IsNull() then return end
	local bs = BotStates[bot:GetPlayerID()]
	if bs ~= nil then
		if bs.task == "stack" and bs.phase == "pull_out" and bs.camp ~= nil and bs.camp.ctype == 0
		and DotaTime() >= bs.targetMinute * 60 - 0.25 then SharedSmallCampStacked[bs.camp.name] = bs.targetMinute end
		ResetState(bs, bot)
	end
end

local function ResolvePullOutDest(bot, camp, bs)
	if bs.task == "pull" then
		local lane = bot:GetAssignedLane()
		local projOrigin = Vector(camp.loc.x + bs.pullDx * 1150, camp.loc.y + bs.pullDy * 1150, camp.loc.z)
		local laneInfo = (lane == LANE_TOP or lane == LANE_BOT) and GetAmountAlongLane(lane, projOrigin) or nil
		if laneInfo ~= nil and type(laneInfo.amount) == "number" then
			local targetAmt = laneInfo.amount
			for _, da in ipairs({ 0, 0.02, -0.02, 0.04, -0.04 }) do
				local pt = GetLocationAlongLane(lane, Clamp(targetAmt + da, 0.05, 0.95))
				if pt ~= nil and IsLocationPassable(pt) then
					return pt, targetAmt
				end
			end
			local fallbackPt = GetLocationAlongLane(lane, Clamp(targetAmt, 0.05, 0.95))
			if fallbackPt ~= nil then return fallbackPt, targetAmt end
		end
	end
	-- Stack pull_out: project full 1350u along the stack ray (never cap to 680u via IsLocationPassable
	-- in Fog of War, which caused ranged neutrals to stop inside the spawn box and shoot the hero!).
	return Vector(Clamp(camp.loc.x + bs.pullDx * 1350, -7600, 7600), Clamp(camp.loc.y + bs.pullDy * 1350, -7600, 7600), camp.loc.z), nil
end

-- Legal allied-wave ETA estimator for synced sidelane pulls
local function GetApproachingAlliedWaveETA(lane, dest)
	if (lane ~= LANE_TOP and lane ~= LANE_BOT) or dest == nil or GetUnitList == nil then return nil end
	local destInfo = GetAmountAlongLane(lane, dest)
	if destInfo == nil or type(destInfo.amount) ~= "number" then return nil end
	local destAmt, bestAmt, bestCreep = destInfo.amount, -1, nil
	for _, c in pairs(GetUnitList(UNIT_LIST_ALLIED_CREEPS) or {}) do
		if J.IsValid(c) and c:IsAlive() and not c:IsIllusion() and not c:IsAncientCreep()
		and string.find(c:GetUnitName() or "", "creep", 1, true) then
			local ci = GetAmountAlongLane(lane, c:GetLocation())
			if ci ~= nil and type(ci.distance) == "number" and ci.distance <= 550
			and type(ci.amount) == "number" and ci.amount < destAmt and (destAmt - ci.amount) <= 0.30
			and ci.amount > bestAmt then
				bestAmt, bestCreep = ci.amount, c
			end
		end
	end
	if bestCreep == nil then return nil end
	local arcDist = math.max(GetUnitToLocationDistance(bestCreep, dest), (destAmt - bestAmt) * 18500.0)
	return arcDist / math.max(290, bestCreep:GetCurrentMovementSpeed() or 325)
end

function SP.Think(bot)
	if bot == nil or bot:IsNull() or not bot:IsAlive() then return false end
	local bs = BotStates[bot:GetPlayerID()]
	if bs == nil or bs.task == nil or bs.camp == nil then SyncNoFarmFlag(bot, nil); return false end
	SyncNoFarmFlag(bot, bs)

	local camp = bs.camp
	local now = DotaTime()
	local curMin = math.floor(now / 60)
	local sec = now % 60
	local atkRangeT = bot:GetAttackRange() or 150
	local isRanged = atkRangeT > 300
	local msT = math.max(270, bot:GetCurrentMovementSpeed() or 300)
	local baseLead = isRanged and 0.55 or 0.45

	-- Pos 5 pull_farm execution: last-hit small-camp neutrals, deny <50% allied creeps so both waves
	-- wipe cleanly together, and finish any leftover neutrals so the camp spawns fresh on :00!
	if bs.phase == "pull_farm" then
		local neuts = GetCampNeutrals(bot, camp.loc, 950)
		if #neuts == 0 then
			if GetUnitToLocationDistance(bot, camp.loc) <= 750 and IsLocationVisible(camp.loc) then
				SharedCampEmptyMin[camp.name] = curMin; SharedSmallCampStacked[camp.name] = nil
			end
			if sec >= 54.0 and GetUnitToLocationDistance(bot, camp.loc) <= 740 then
				bot:Action_MoveToLocation(Vector(camp.loc.x + bs.pullDx * 860, camp.loc.y + bs.pullDy * 860, camp.loc.z))
				return true
			end
			bs.lastPullDoneAt = now; ResetState(bs); return true
		end
		local allyAll, allyPull = bot:GetNearbyLaneCreeps(1400, false) or {}, {}
		local sumAllyHp, sumNeutHp = 0, 0
		for _, nc in ipairs(neuts) do sumNeutHp = sumNeutHp + (nc:GetHealth() or 0) end
		for _, lc in ipairs(allyAll) do
			if J.IsValid(lc) and lc:IsAlive() and GetUnitToLocationDistance(lc, camp.loc) <= 1050 then
				allyPull[#allyPull + 1] = lc; sumAllyHp = sumAllyHp + (lc:GetHealth() or 0)
			end
		end
		local rawDmg, isLongRanged = math.max(35, bot:GetAttackDamage() or 50), (atkRangeT >= 480)
		local lhMult, atkPtSec = isRanged and 1.20 or 1.22, (bot.GetAttackPoint and bot:GetAttackPoint() or 0.45) / math.max(0.5, bot.GetAttackSpeed and bot:GetAttackSpeed() or 1.0)
		local killN, lowN, killD, lowD, takingAggro = nil, nil, nil, nil, bot:WasRecentlyDamagedByCreep(0.6)
		for _, nc in ipairs(neuts) do
			if nc:GetAttackTarget() == bot then takingAggro = true end
			local hp, hitCnt, inFlN = nc:GetHealth() or 9999, 0, 0
			for _, lc in ipairs(allyPull) do if lc:GetAttackTarget() == nc then hitCnt = hitCnt + 1 end end
			for _, prj in ipairs(nc.GetIncomingTrackingProjectiles and (nc:GetIncomingTrackingProjectiles() or {}) or {}) do
				if prj ~= nil and prj.is_attack and prj.caster ~= nil and not prj.caster:IsNull() then inFlN = inFlN + ((prj.caster:GetAttackDamage() or 20) * 0.85) end
			end
			local act = (nc.GetActualIncomingDamage and nc:GetActualIncomingDamage(rawDmg, DAMAGE_TYPE_PHYSICAL)) or (rawDmg * 0.85)
			local swingSecN = math.max(0, GetUnitToUnitDistance(bot, nc) - atkRangeT) / msT + atkPtSec + 0.14
			local incN = inFlN + math.max(0, hitCnt - (inFlN > 0 and 1 or 0)) * (swingSecN * 28)
			if (hp - incN) <= act * lhMult and (killN == nil or hp < (killN:GetHealth() or 9999)) then killN = nc end
			if lowN == nil or hp < (lowN:GetHealth() or 9999) then lowN = nc end
		end
		for _, lc in ipairs(allyPull) do
			if J.GetHP(lc) < 0.50 then
				local hp = lc:GetHealth() or 9999
				local act = (lc.GetActualIncomingDamage and lc:GetActualIncomingDamage(rawDmg, DAMAGE_TYPE_PHYSICAL)) or (rawDmg * 0.85)
				if hp <= act * (isRanged and 1.75 or 1.40) and (killD == nil or hp < (killD:GetHealth() or 9999)) then killD = lc end
				if lowD == nil or hp < (lowD:GetHealth() or 9999) then lowD = lc end
			end
		end
		if killN ~= nil and not bot:IsDisarmed() then if not (bot:GetCurrentActionType() == BOT_ACTION_TYPE_ATTACK and bot:GetAttackTarget() == killN) then bot:Action_AttackUnit(killN, true) end; return true end
		local lowNHp = lowN and (lowN:GetHealth() or 9999) or 9999
		local nearKillN, imminentNeut = (lowN ~= nil and (lowNHp <= rawDmg * 2.8 + 60 or J.GetHP(lowN) <= 0.42)), (lowN ~= nil and lowNHp <= rawDmg * 2.3 + 45)
		if #allyPull > 0 and takingAggro then
			if nearKillN and J.GetHP(bot) >= (#neuts >= 5 and 0.50 or 0.38) then
				local hnMax, hnMin = (atkRangeT <= 200) and math.max(atkRangeT - 5, 145) or math.max(atkRangeT + 65, 215), (atkRangeT <= 200) and math.max(atkRangeT - 45, 105) or math.max(atkRangeT + 15, 165)
				local holdNear = PickPassableRayPoint(lowN:GetLocation(), bs.pullDx, bs.pullDy, hnMax, hnMin)
				if GetUnitToLocationDistance(bot, holdNear) > 20 then bot:Action_MoveToLocation(holdNear)
				elseif not bot:IsFacingLocation(lowN:GetLocation(), 40) then bot:Action_MoveToLocation(J.VectorTowards(bot:GetLocation(), lowN:GetLocation(), 24))
				else bot:Action_ClearActions(false) end
			elseif lowD ~= nil and not bot:IsDisarmed() then bot:Action_AttackUnit(lowD, true)
			else bot:Action_MoveToLocation(PickPassableRayPoint(camp.loc, bs.pullDx, bs.pullDy, 740, 620)) end
			return true
		end
		local finishBeforeRespawn = (sec >= 48.0 and #neuts <= 2 and sumNeutHp <= 560 and lowN ~= nil and (#allyPull > 0 or J.GetHP(bot) >= 0.50 or sumNeutHp <= 260))
		local canSoloFinish = (#allyPull == 0 and (J.GetHP(bot) >= 0.58 or (#neuts <= 2 and sumNeutHp <= 300 and J.GetHP(bot) >= 0.44)))
		local whittleNeutrals = (#allyPull > 0 and lowN ~= nil and not nearKillN and sumNeutHp > sumAllyHp * 1.05 and (isLongRanged or (J.GetHP(bot) >= 0.55 and #neuts <= 3)))
		local target = (finishBeforeRespawn and lowN or nil) or ((not imminentNeut) and killD or nil) or (whittleNeutrals and lowN or nil)
			or ((#allyPull > 0 and lowD ~= nil and not nearKillN) and lowD or nil) or (canSoloFinish and lowN or nil)
		if target ~= nil and not bot:IsDisarmed() then bot:Action_AttackUnit(target, true)
		elseif #allyPull > 0 and not takingAggro and lowN ~= nil and J.GetHP(lowN) < 0.98 and (lowNHp <= rawDmg * 5.2 + 110 or J.GetHP(lowN) <= 0.82) then
			local pMax, pMin = (atkRangeT <= 200) and math.max(atkRangeT - 20, 115) or math.max(atkRangeT + 15, 165), (atkRangeT <= 200) and math.max(atkRangeT - 55, 85) or math.max(atkRangeT - 25, 125)
			local prepPt = PickPassableRayPoint(lowN:GetLocation(), bs.pullDx, bs.pullDy, pMax, pMin)
			if GetUnitToLocationDistance(bot, prepPt) > 45 then bot:Action_MoveToLocation(prepPt)
			elseif not bot:IsFacingLocation(lowN:GetLocation(), 40) then bot:Action_MoveToLocation(J.VectorTowards(bot:GetLocation(), lowN:GetLocation(), 24))
			else bot:Action_ClearActions(false) end
		else
			local holdMax = (not isLongRanged and #neuts >= 4) and 580 or Clamp(atkRangeT - 25, 300, 520)
			local holdMin = (not isLongRanged and #neuts >= 4) and 480 or 260
			local holdPt = PickPassableRayPoint(camp.loc, bs.pullDx, bs.pullDy, holdMax, holdMin)
			if GetUnitToLocationDistance(bot, holdPt) > 90 then bot:Action_MoveToLocation(holdPt) else bot:Action_ClearActions(false) end
		end
		return true
	end

	-- Pull-out phase: sprint to pull-arrow lane intercept (or stack arrow vector)
	if bs.phase == "pull_out" then
		local dest, minCreepAmt = ResolvePullOutDest(bot, camp, bs)
		if bs.task == "pull" then
			local lane = bot:GetAssignedLane()
			local neutrals = GetCampNeutrals(bot, camp.loc, 1900)
			local allyCreeps = bot:GetNearbyLaneCreeps(1600, false) or {}
			for _, nc in ipairs(neutrals) do
				for _, lc in ipairs(allyCreeps) do
					if J.IsValid(lc) and lc:IsAlive() and ((lc:GetAttackTarget() == nc) or (nc:GetAttackTarget() == lc)) then
						if camp.ctype == 0 then
							SharedSmallCampStacked[camp.name] = nil; bs.phase = "pull_farm"; bs.pullFarmStartAt = now; SyncNoFarmFlag(bot, bs); return true
						end
						bs.lastPullDoneAt = now; ResetState(bs, bot); return true
					end
				end
			end
			local bestLaneCreep, bestDist = nil, 650
			for _, lc in ipairs(allyCreeps) do
				if J.IsValid(lc) and lc:IsAlive() then
					local ci = (minCreepAmt ~= nil) and GetAmountAlongLane(lane, lc:GetLocation()) or nil
					if minCreepAmt == nil or (ci ~= nil and type(ci.amount) == "number" and ci.amount >= minCreepAmt - 0.012) then
						local d = GetUnitToLocationDistance(lc, dest)
						if d < bestDist then bestDist, bestLaneCreep = d, lc end
					end
				end
			end
			if bestLaneCreep ~= nil then dest = bestLaneCreep:GetLocation() end
		end
		bot:Action_MoveToLocation(dest)
		return true
	end

	local neutrals = GetCampNeutrals(bot, camp.loc, 950)
	local distToCamp = GetUnitToLocationDistance(bot, camp.loc)
	if distToCamp <= 260 and IsLocationVisible(camp.loc) and #neutrals == 0 then
		SharedCampEmptyMin[camp.name] = curMin; ResetState(bs); return true
	end
	if bs.task == "pull" and camp.ctype == 0 and distToCamp <= 300 and IsLocationVisible(camp.loc) and #neutrals >= 1 and not IsSmallCampStackedVis(neutrals) and not (IsNighttime() and SharedCampNightHealer[camp.name] == true) then
		SharedSmallCampStacked[camp.name] = nil; ResetState(bs); return true
	end

	local pullDest = (bs.task == "pull") and ResolvePullOutDest(bot, camp, bs) or nil
	local waveETA = (bs.task == "pull") and GetApproachingAlliedWaveETA(bot:GetAssignedLane(), pullDest) or nil
	local maxNeutRange, hasHealerNeut, hasMeleeNeut = 150, false, false
	for _, nc in ipairs(neutrals) do
		local nr = (nc.GetAttackRange and nc:GetAttackRange()) or 150
		if nr > maxNeutRange then maxNeutRange = nr end
		if nr < 250 then hasMeleeNeut = true end
		if string.find(nc:GetUnitName() or "", "high_priest", 1, true) then hasHealerNeut = true end
	end
	local todNow = (GetTimeOfDay ~= nil) and GetTimeOfDay() or 0.5
	local bodyPullStack = (bs.task == "stack" and hasHealerNeut and todNow >= 0.25 and todNow < 0.75)
	-- Daytime >=400-range camps auto-aggro melee at ~380u; mixed melee+ranged caps shift at 0.55s so melee doesn't leash back before :00.
	local daytimeLongRangedMelee = (bs.task == "stack" and not isRanged and not hasHealerNeut
		and todNow >= 0.25 and todNow < 0.75 and maxNeutRange >= 400)
	local effReach = bodyPullStack and 340 or (daytimeLongRangedMelee and 370 or atkRangeT)
	local shiftReach = bodyPullStack and 220 or (daytimeLongRangedMelee and atkRangeT or effReach)
	local leadBase = bodyPullStack and 0.95 or (daytimeLongRangedMelee and 0.25 or baseLead)
	local leadTime = leadBase + math.max(0, math.min(distToCamp, 520) - effReach) / msT
	local mixedMeleeRanged = (hasMeleeNeut and not hasHealerNeut)
	local rangedNeutShift = (bs.task == "stack" and camp.stackStart >= 54.5 and maxNeutRange >= 300 and (maxNeutRange > shiftReach or hasHealerNeut))
		and Clamp(math.max(0, maxNeutRange - shiftReach) / msT + (hasHealerNeut and (bodyPullStack and 0.27 or 0.85) or 0.40),
			hasHealerNeut and (bodyPullStack and 1.15 or 1.15) or (mixedMeleeRanged and 0.45 or 0.85), hasHealerNeut and (bodyPullStack and 1.22 or 1.65) or (mixedMeleeRanged and 0.55 or 1.45)) or 0
	local effStackStart, pullChaseSec = camp.stackStart - rangedNeutShift, (pullDest ~= nil) and (Clamp(J.GetDistance(camp.loc, pullDest) / 320.0, 2.0, 4.6) + leadTime) or 4.2
	local triggerSec, stagingLoc, aggroReach = (bs.task == "stack") and (effStackStart - leadTime) or ((bs.pullStartSec + bs.pullEndSec) * 0.5 - leadTime), PickStagingPoint(bot, camp, bs.pullDx, bs.pullDy), math.max(580, atkRangeT + 150)
	if bs.phase == "approach" then
		local readyTime
		if bs.task == "pull" then
			local winSpan = WrapMod60(bs.pullEndSec - bs.pullStartSec) + leadTime + 3.0
			readyTime = (waveETA ~= nil and WrapMod60(sec - (bs.pullStartSec - 2.2)) <= winSpan + 2.2) and (waveETA <= pullChaseSec and waveETA >= 0.8) or (WrapMod60(sec - triggerSec) <= winSpan)
		else readyTime = (sec >= triggerSec) end
		if readyTime and (distToCamp <= aggroReach or (#neutrals > 0 and GetUnitToUnitDistance(bot, neutrals[1]) <= aggroReach)) then
			bs.phase = "aggro"
		else
			local moveGoal, imminent = stagingLoc, (bs.task == "pull") and (WrapMod60(triggerSec - sec) <= 1.2 or readyTime) or (sec >= triggerSec - 1.2)
			if imminent and distToCamp > aggroReach and GetUnitToLocationDistance(bot, stagingLoc) > distToCamp + 120 then moveGoal = (#neutrals > 0) and neutrals[1]:GetLocation() or camp.loc end
			local earlyAggro = bot:WasRecentlyDamagedByCreep(0.6)
			if not earlyAggro then for _, nc in ipairs(neutrals) do if nc:GetAttackTarget() == bot then earlyAggro = true; break end end end
			if earlyAggro then bot:Action_MoveToLocation(PickPassableRayPoint(camp.loc, bs.pullDx, bs.pullDy, 680, 520))
			elseif GetUnitToLocationDistance(bot, moveGoal) > 65 then bot:Action_MoveToLocation(moveGoal)
			else bot:Action_ClearActions(false) end
			return true
		end
	end

	-- Aggro phase: draw neutral aggro once (body-pull daytime healer-troll camps without attacking!), then sprint along pull ray!
	if bs.phase == "aggro" then
		local aggroed = bot:WasRecentlyDamagedByCreep(1.0)
		if not aggroed then
			for _, nc in ipairs(neutrals) do
				if nc:GetAttackTarget() == bot or (bs.aggroIssuedAt > 0 and (now - bs.aggroIssuedAt) >= 0.35 and GetUnitToLocationDistance(nc, camp.loc) > 190) then aggroed = true; break end
			end
		end
		local lastAtkT = (bot.GetLastAttackTime and bot:GetLastAttackTime()) or -100
		local shotLaunched = (bs.aggroIssuedAt > 0) and ((bs.aggroIssuedGameTime ~= nil and bs.aggroIssuedGameTime > 0 and lastAtkT >= bs.aggroIssuedGameTime + 0.02) or ((now - bs.aggroIssuedAt) >= (isRanged and 1.05 or 0.85)))
		local confirmedAggro = (bs.aggroIssuedAt > 0 and (shotLaunched or (aggroed and (now - bs.aggroIssuedAt) >= 0.20))) or ((bot:IsDisarmed() or not isRanged or bodyPullStack) and aggroed)
		if confirmedAggro and ((bs.task ~= "stack") or (sec >= effStackStart - 0.20)) then
			bs.phase, bs.pullOutAt = "pull_out", now; bot:Action_MoveToLocation(ResolvePullOutDest(bot, camp, bs)); return true
		end
		local missed = (bs.task == "pull") and IsPullWindowMissed(sec, bs.pullEndSec) or (sec > camp.stackEnd + 0.8)
		if bs.aggroIssuedAt < 0 and missed then ResetState(bs); return true end
		if #neutrals > 0 then
			local target, bestD = neutrals[1], GetUnitToUnitDistance(bot, neutrals[1])
			for i = 2, #neutrals do
				local d = GetUnitToUnitDistance(bot, neutrals[i])
				if hasHealerNeut and not bodyPullStack then if (neutrals[i]:GetHealth() or 0) > (target:GetHealth() or 0) then bestD, target = d, neutrals[i] end
				elseif d < bestD then bestD, target = d, neutrals[i] end
			end
			if (not bodyPullStack) and (not bot:IsDisarmed()) and bestD <= math.max(175, atkRangeT + 15) then
				if bs.aggroIssuedAt < 0 then bs.aggroIssuedAt, bs.aggroIssuedGameTime = now, GameTime() end
				bot:Action_AttackUnit(target, true)
			else bot:Action_MoveToLocation(target:GetLocation()) end
		else bot:Action_MoveToLocation(camp.loc) end
		return true
	end
	return false
end
return SP
