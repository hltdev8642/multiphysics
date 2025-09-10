-- IBSIT-inspired subsystem: impact-based structural integrity
-- Keys under savegame.mod.mphys.ibsit.*

-- Scope-local module table accessible after #include paste
---@diagnostic disable: undefined-global
local ibsit = {}
local lastCollapseTime = 0

local function ensure_defaults()
	if not HasKey("savegame.mod.mphys.ibsit.init") then
		SetBool("savegame.mod.mphys.ibsit.init", true)
		SetBool("savegame.mod.mphys.ibsit.enable", true)
		SetInt("savegame.mod.mphys.ibsit.dust_amt", 40)
		SetInt("savegame.mod.mphys.ibsit.wood_size", 100)
		SetInt("savegame.mod.mphys.ibsit.stone_size", 75)
		SetInt("savegame.mod.mphys.ibsit.metal_size", 50)
		SetInt("savegame.mod.mphys.ibsit.momentum", 12) -- 2^momentum threshold scale
		-- gravity collapse settings
		SetBool("savegame.mod.mphys.ibsit.collapse_enable", false)
		SetInt("savegame.mod.mphys.ibsit.collapse_strength", 40)
	end
end

local function sizes()
	local wb = GetInt("savegame.mod.mphys.ibsit.wood_size")/100
	local mb = GetInt("savegame.mod.mphys.ibsit.stone_size")/100
	local hb = GetInt("savegame.mod.mphys.ibsit.metal_size")/100
	return wb,mb,hb
end

local function on_break_event()
	if not HasKey("game.break") then return end
	if not GetBool("savegame.mod.mphys.ibsit.enable") then return end
	local breaksize = GetFloat("game.break.size")
	local bp = Vec(GetFloat("game.break.x"), GetFloat("game.break.y"), GetFloat("game.break.z"))
	local th = 2^GetInt("savegame.mod.mphys.ibsit.momentum")
	local wb,mb,hb = sizes()
	local collapse = GetBool("savegame.mod.mphys.ibsit.collapse_enable")
	local collapseStr = GetInt("savegame.mod.mphys.ibsit.collapse_strength")
	-- Query bodies in a region around breakpoint
	QueryRequire("physical dynamic large")
	local mi = Vec(bp[1]-breaksize, bp[2]-breaksize, bp[3]-breaksize)
	local ma = Vec(bp[1]+breaksize, bp[2]+breaksize, bp[3]+breaksize)
	local bodies = QueryAabbBodies(mi, ma)
	for i=1,#bodies do
		local b = bodies[i]
		if IsBodyBroken(b) and IsBodyActive(b) then
			local vel = GetBodyVelocity(b)
			local a = VecLength(vel) * GetBodyMass(b)
			if a > th then
				-- Create a few clustered holes from impact
				local tr = GetBodyTransform(b)
				local c = TransformToParentPoint(tr, GetBodyCenterOfMass(b))
				local impactPos = VecLerp(bp, c, 0.5)
				for r=15,5,-5 do
					MakeHole(impactPos, wb*r, mb*r, hb*r)
				end
				-- simple debris smoke
				ParticleReset()
				ParticleType("smoke")
				ParticleColor(0.6,0.55,0.5)
				ParticleAlpha(1,0,"easein")
				ParticleRadius(0.1,0.4,"easeout")
				for k=1,math.min(10, GetInt("savegame.mod.mphys.ibsit.dust_amt")//4) do
					SpawnParticle(impactPos, vel, 1.5)
				end

				-- gravity collapse: apply a downward impulse with slight inward bias
				if collapse and collapseStr > 0 then
					local now = GetTime()
					if now - lastCollapseTime > 0.06 then
						lastCollapseTime = now
						local dirDown = Vec(0,-1,0)
						local inward = VecNormalize(VecSub(bp, c))
						local dir = VecNormalize(VecAdd(dirDown, VecScale(inward, 0.4)))
						local mag = math.min(2000, collapseStr * 15)
						local imp = VecScale(dir, mag)
						ApplyBodyImpulse(b, c, imp)
					end
				end
			end
		end
	end
end

function ibsit.init()
	ensure_defaults()
end

function ibsit.tick(dt)
	on_break_event()
end

function ibsit.update(dt) end
function ibsit.postUpdate() end
function ibsit.draw() end
return ibsit
