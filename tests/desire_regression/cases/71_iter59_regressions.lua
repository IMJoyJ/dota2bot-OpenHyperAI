-- ============================================================================
-- 71_iter59_regressions.lua (100% STRICTLY NEUTRAL — zero hero/ability/item literals)
-- Iter-59 Systemic Regression:
--   1) In pull_farm with 0 allied lane creeps left to tank and >=2 neutrals
--      still alive (sumNeutHp > 260), a Pos 5 below 56% HP MUST abort pull_farm
--      even when ONE neutral happens to be <=180 HP (stops Pos 5 dying to a
--      double-stacked small camp while finishing one low-HP creep).
-- ============================================================================

Test({
	id = "R57-PULL-FARM-MULTI-NEUTRAL-NO-TANK-ABORTS-EVEN-WITH-ONE-LOW-CREEP",
	name = "R57: Pos 5 pull_farm with 0 allied lane creeps tanking and >=2 neutrals (>260 total HP) aborts below 56% HP even if one neutral is <=180 HP",
	source = "R57 / aba_stack_pull.lua (noTankDanger multi-neutral HP guard)",
}, function()
	local smallLoc = Vector(3978.5, -5026.5, 136.0)
	local w = BuildWorld({
		myTeam = TEAM_RADIANT, time = 8 * 60 + 20.0, activeBotIdx = 5,
		allies = {
			{ pid = 0, pos = 1, lane = LANE_BOT, nw = 2000, level = 5, hpPct = 0.80, loc = Vector(6100, -4100, 128) },
			{ pid = 1, pos = 2, lane = LANE_MID, nw = 2500, level = 7, hpPct = 0.90, loc = Vector(0, 0, 128) },
			{ pid = 2, pos = 3, lane = LANE_TOP, nw = 2000, level = 5, hpPct = 0.85, loc = Vector(-6000, 4800, 128) },
			{ pid = 3, pos = 4, lane = LANE_TOP, nw = 1500, level = 4, hpPct = 0.85, loc = Vector(-5900, 4700, 128) },
			{ pid = 4, pos = 5, lane = LANE_BOT, nw = 1400, level = 4, hpPct = 0.72, loc = Vector(smallLoc.x + 120, smallLoc.y, 136) },
		},
		enemies = {
			{ pid = 5, pos = 1, lane = LANE_TOP, level = 5, loc = Vector(-4900, 5400, 128) },
			{ pid = 6, pos = 2, lane = LANE_MID, level = 5, loc = Vector(500, 500, 128) },
			{ pid = 7, pos = 3, lane = LANE_BOT, level = 5, loc = Vector(6100, -3500, 128) },
			{ pid = 8, pos = 4, lane = LANE_BOT, level = 4, loc = Vector(6200, -3400, 128) },
			{ pid = 9, pos = 5, lane = LANE_TOP, level = 4, loc = Vector(-4800, 5300, 128) },
		},
		laneFrontLoc = { [TEAM_RADIANT] = { [LANE_BOT] = Vector(6100, -4100, 128) }, [TEAM_DIRE] = { [LANE_BOT] = Vector(6200, -4000, 128) } },
		laneFrontAmount = { [TEAM_RADIANT] = { [LANE_BOT] = 0.48 } },
		neutralCreeps = {
			{ loc = smallLoc, hp = 140, maxHp = 400 },
		},
	})

	local SP = require(GetScriptDirectory() .. '/FunLib/aba_stack_pull')
	-- 1) Enter pull_farm cleanly when healthy (72% HP) on a leftover low-HP neutral
	local dEnter = SP.GetDesire(w.allies[5])
	AssertGe(dEnter or 0, 0.85, string.format("Precondition: healthy Pos 5 with 1 low-HP leftover neutral enters pull_farm (got %.2f)", dEnter or 0))

	-- 2) Now 4 neutrals remain (one <=180 HP + three healthy) with 0 allied lane creeps tanking, and Pos 5 drops to 48% HP -> MUST abort pull_farm!
	w.allies[5]._hp = math.floor(w.allies[5]._maxHp * 0.48)
	local baseNeut = WORLD.neutralCreeps[1]
	for idx = 2, 4 do
		local c = {}
		for k, v in pairs(baseNeut) do c[k] = v end
		c._hp = 380
		c._maxHp = 400
		c._loc = Vector(smallLoc.x + idx * 15, smallLoc.y, 136)
		setmetatable(c, getmetatable(baseNeut))
		WORLD.neutralCreeps[idx] = c
	end
	WORLD.time = 8 * 60 + 22.0
	local dAbort = SP.GetDesire(w.allies[5])
	AssertLe(dAbort or 0, 0.01, string.format("Pos 5 at 48%% HP with 0 tanking lane creeps and 4 neutrals must abort pull_farm even if 1 neutral is <=180 HP (got %.2f)", dAbort or 0))
end)

Test({
	id = "R57-TEAM-ROAM-NEVER-DIVES-ALIVE-ENEMY-T2-WITHOUT-PUSH",
	name = "R57: When pushCampaign is inactive, team_roam MUST NOT dive an alive enemy T2 tower at 0.86 desire chasing healthy enemies while a top core is across the map",
	source = "R57 / team_roam/desire.lua (IsUnsafeEnemyTowerDive)",
}, function()
	local w = BuildWorld({
		myTeam = TEAM_DIRE, time = 20 * 60 + 30, activeBotIdx = 4,
		deadTowers = { [TEAM_RADIANT] = { [TOWER_MID_1] = true } },
		allies = {
			{ pid = 0, pos = 1, nw = 5500, level = 12, hpPct = 0.70, recentHeroDmg = 0.5, activeMode = BOT_MODE_ATTACK, loc = Vector(-3000, -2500, 128) },
			{ pid = 1, pos = 2, nw = 7500, level = 14, hpPct = 0.80, loc = Vector(5900, 0, 128) }, -- top core 9000u away!
			{ pid = 2, pos = 3, nw = 5000, level = 12, hpPct = 0.60, loc = Vector(-3050, -2570, 128) },
			{ pid = 3, pos = 4, nw = 4000, level = 10, hpPct = 0.65, activeMode = BOT_MODE_TEAM_ROAM, loc = Vector(-2990, -2520, 128) },
			{ pid = 4, pos = 5, nw = 3600, level = 10, hpPct = 0.55, loc = Vector(-2995, -2660, 128) },
		},
		enemies = {
			{ pid = 5, pos = 1, nw = 4600, level = 11, hpPct = 0.90, loc = Vector(-3210, -2450, 128) }, -- within 600u of Radiant Mid T2 (-3550,-2780)!
			{ pid = 6, pos = 2, nw = 5800, level = 13, hpPct = 0.90, loc = Vector(-3150, -2520, 128) },
			{ pid = 7, pos = 3, nw = 5400, level = 12, hpPct = 0.85, loc = Vector(-3200, -2500, 128) },
			{ pid = 8, pos = 4, nw = 4300, level = 10, alive = false, loc = Vector(-3575, -710, 128) },
			{ pid = 9, pos = 5, nw = 3200, level = 10, hpPct = 0.60, loc = Vector(-3600, -2900, 128) },
		},
	})
	w.State.pushCampaign = nil
	local TRDesire = require(GetScriptDirectory() .. '/FunLib/team_roam/desire')
	local trState = {
		botName = w.allies[4]:GetUnitName(),
		team = TEAM_DIRE,
		lastIdleStateCheck = WORLD.time,
		isInIdleState = false,
		beInitDone = true,
		bePvNMode = false,
		IsHeroCore = false,
		IsSupport = true,
		fLastHitCooldownUntil = WORLD.time + 10,
		hTargetCreepLockUntil = -90,
		ConsiderDroppedTime = WORLD.time,
		SwappedCheeseTime = WORLD.time,
		SwappedClarityTime = WORLD.time,
		SwappedFlaskTime = WORLD.time,
		SwappedSmokeTime = WORLD.time,
		SwappedRefresherShardTime = WORLD.time,
		SwappedMoonshardTime = WORLD.time,
		lastCheckBotToDropTime = WORLD.time,
		ignorePickupList = {},
		TARGET_LOCK_SEC = 1.2,
		targetLockUntil = -90,
		AttackSpecialUnit = { GetDesire = function() return 0 end },
		towerTime = 0,
		towerCreepTime = 0,
		towerCreepMode = false,
	}
	local dTr = TRDesire.GetDesire(w.allies[4], trState)
	AssertLe(dTr or 0, 0.25, string.format("Support team_roam must NOT dive alive enemy Mid T2 at 0.86 when pushCampaign is inactive (got %.2f)", dTr or 0))
end)
