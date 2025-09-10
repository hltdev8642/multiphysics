-- PRGD-inspired subsystem: FPS-based cleanup, dust, crumble/explode, force, violence
-- Minimal, safe subset leaning on Teardown API listed in ref/function_list.lua
-- Uses savegame.mod.mphys.prgd.* keys to avoid collisions

---@diagnostic disable: undefined-global
local M = {}

-- Local cache
local framesPerSecond = 60
local frameCounter = 0
local lastFpsStamp = 0
local lastEffectTime = 0

local function ensure_defaults()
	if not HasKey("savegame.mod.mphys.prgd.init") then
		SetBool("savegame.mod.mphys.prgd.init", true)
		SetBool("savegame.mod.mphys.prgd.enable", true)
		SetBool("savegame.mod.mphys.prgd.fps_control", true)
		SetInt("savegame.mod.mphys.prgd.fps_target", 45)
		SetInt("savegame.mod.mphys.prgd.sdf_maxmass", 7) -- small debris filter threshold
		SetInt("savegame.mod.mphys.prgd.dbf_distance", 120)
		SetInt("savegame.mod.mphys.prgd.dbf_aggr", 5)
		SetInt("savegame.mod.mphys.prgd.lff_maxmass", 2000)
		SetBool("savegame.mod.mphys.prgd.lights_off", false)
		-- Effects (safe subset)
		SetBool("savegame.mod.mphys.prgd.effects_enable", true)
		SetBool("savegame.mod.mphys.prgd.dust", true)
		SetInt("savegame.mod.mphys.prgd.dust_amt", 30)
		SetBool("savegame.mod.mphys.prgd.explosion", false)
		SetInt("savegame.mod.mphys.prgd.explosion_scale", 6)
		SetBool("savegame.mod.mphys.prgd.fire", false)
		SetInt("savegame.mod.mphys.prgd.fire_chance", 20) -- percent
	end
end

local function disable_dynamic_lights_once()
	if not GetBool("savegame.mod.mphys.prgd.lights_done") and GetBool("savegame.mod.mphys.prgd.lights_off") then
		local min,max = Vec(-math.huge,-math.huge,-math.huge), Vec(math.huge,math.huge,math.huge)
		local shapes = QueryAabbShapes(min,max)
		for i=1,#shapes do
			local ls = GetShapeLights(shapes[i])
			for j=1,#ls do
				SetLightEnabled(ls[j], false)
			end
		end
		SetBool("savegame.mod.mphys.prgd.lights_done", true)
	end
end

local function fps_counter()
	frameCounter = frameCounter + 1
	local now = GetTime()
	if now - lastFpsStamp >= 1.0 then
		framesPerSecond = frameCounter
		frameCounter = 0
		lastFpsStamp = now
	end
end

local function maybe_cleanup_debris()
	if not GetBool("savegame.mod.mphys.prgd.fps_control") then return end
	local target = GetInt("savegame.mod.mphys.prgd.fps_target")
	if framesPerSecond >= target then return end
	local dbfDist = GetInt("savegame.mod.mphys.prgd.dbf_distance")
	local maxMass = GetInt("savegame.mod.mphys.prgd.lff_maxmass")
	local cam = GetPlayerCameraTransform()
	local c = cam.pos
	local r = dbfDist
	local mi = Vec(c[1]-r, c[2]-r, c[3]-r)
	local ma = Vec(c[1]+r, c[2]+r, c[3]+r)
	QueryRequire("physical dynamic")
	local bodies = QueryAabbBodies(mi, ma)
	for i=1,#bodies do
		local b = bodies[i]
		if IsBodyBroken(b) and GetBodyMass(b) < maxMass then
			Delete(b)
		end
	end
end

local function handle_break_effects()
	if not GetBool("savegame.mod.mphys.prgd.effects_enable") then return end
	if not HasKey("game.break") then return end
	-- throttle effects to avoid spamming
	local now = GetTime()
	if now - lastEffectTime < 0.08 then return end
	lastEffectTime = now

	local bp = Vec(GetFloat("game.break.x"), GetFloat("game.break.y"), GetFloat("game.break.z"))
	local dustOn = GetBool("savegame.mod.mphys.prgd.dust")
	local dustAmt = GetInt("savegame.mod.mphys.prgd.dust_amt")
	local expOn = GetBool("savegame.mod.mphys.prgd.explosion")
	local expScale = GetInt("savegame.mod.mphys.prgd.explosion_scale")
	local fireOn = GetBool("savegame.mod.mphys.prgd.fire")
	local fireChance = GetInt("savegame.mod.mphys.prgd.fire_chance")

	if dustOn and dustAmt > 0 then
		ParticleReset()
		ParticleType("smoke")
		ParticleColor(0.6,0.58,0.55)
		ParticleAlpha(0.9,0,"easein")
		ParticleRadius(0.1,0.5,"easeout")
		ParticleGravity(0.2)
		local n = math.min(40, dustAmt)
		for i=1,n do
			local rv = Vec((math.random()-0.5)*2, math.random()*1.2, (math.random()-0.5)*2)
			SpawnParticle(bp, rv, 1.2)
		end
	end

	if expOn and expScale > 0 then
		local s = math.max(1, math.min(20, expScale))
		Explosion(bp, s)
	end

	if fireOn and fireChance > 0 then
		if math.random(100) <= math.min(100, fireChance) then
			SpawnFire(bp)
		end
	end
end

function M.init()
	ensure_defaults()
end

function M.tick(dt)
	if not GetBool("savegame.mod.mphys.prgd.enable") then return end
	fps_counter()
	disable_dynamic_lights_once()
	maybe_cleanup_debris()
	handle_break_effects()
end

function M.update(dt) end
function M.postUpdate() end
function M.draw() end

return M
