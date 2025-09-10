-- MBCS-inspired subsystem: mass-based collateral checks
-- Keys under savegame.mod.mphys.mbcs.*

---@diagnostic disable: undefined-global
local M = {}
local lastMBCSTime = 0

local function ensure_defaults()
	if not HasKey("savegame.mod.mphys.mbcs.init") then
		SetBool("savegame.mod.mphys.mbcs.init", true)
		SetBool("savegame.mod.mphys.mbcs.enable", true)
		SetInt("savegame.mod.mphys.mbcs.mass", 8)       -- exponent for 2^mass threshold
		SetInt("savegame.mod.mphys.mbcs.fall_distance", 4)
		SetInt("savegame.mod.mphys.mbcs.wood_size", 100)
		SetInt("savegame.mod.mphys.mbcs.stone_size", 75)
		SetInt("savegame.mod.mphys.mbcs.metal_size", 50)
	end
end

local function damage_coeffs()
	return GetInt("savegame.mod.mphys.mbcs.wood_size")/100,
	       GetInt("savegame.mod.mphys.mbcs.stone_size")/100,
	       GetInt("savegame.mod.mphys.mbcs.metal_size")/100
end

local function GetBodyVoxelCount(body)
	local count = 0
	local shapes = GetBodyShapes(body)
	for i=1,#shapes do
		count = count + GetShapeVoxelCount(shapes[i])
	end
	return count
end

function M.init()
	ensure_defaults()
end

function M.tick(dt)
	if not GetBool("savegame.mod.mphys.mbcs.enable") then return end
	-- basic per-tick rate limit
	local now = GetTime()
	if now - lastMBCSTime < 0.03 then return end
	lastMBCSTime = now
	-- Use game.break as a cheap trigger window for checks
	if not HasKey("game.break") then return end
	local breaksize = GetFloat("game.break.size")
	local bp = Vec(GetFloat("game.break.x"), GetFloat("game.break.y"), GetFloat("game.break.z"))
	local dist = GetInt("savegame.mod.mphys.mbcs.fall_distance")
	local wb,mb,hb = damage_coeffs()
	QueryRequire("physical dynamic large")
	local mi = Vec(bp[1]-breaksize, bp[2]-breaksize, bp[3]-breaksize)
	local ma = Vec(bp[1]+breaksize, bp[2]+breaksize, bp[3]+breaksize)
	local bodies = QueryAabbBodies(mi, ma)
	local angle = 0.707 * dist
	local threshold = 2 ^ GetInt("savegame.mod.mphys.mbcs.mass")
	for i=1,#bodies do
		local b = bodies[i]
		if IsBodyBroken(b) and IsBodyActive(b) then
			local c = TransformToParentPoint(GetBodyTransform(b), GetBodyCenterOfMass(b))
			local d = VecSub(c, bp)
			if VecLength(d) > dist then
				local vox = GetBodyVoxelCount(b)
				local m = GetBodyMass(b)
				if m < vox*0.5 or vox*10 < m then m = m * 0.5 end
				local shapes = GetBodyShapes(b)
				for s=1,#shapes do
					local shape = shapes[s]
					local ok, tc, n = GetShapeClosestPoint(shape, bp)
					if ok then
						local x = VecDot(d, n)
						if x > angle then
							x = x * m
							if x > threshold then
								local limit = 0
								for r=math.sqrt((x * 5)/threshold),0,-5 do
									limit = limit + 1
									if limit > 12 then break end
									local p = tc
									MakeHole(p, wb*r, mb*r, hb*r)
								end
							end
						end
					end
				end
				SetTag(b, "mphys_mbcs_gc")
			end
		end
	end
end

function M.update(dt)
	-- garbage collection of processed bodies
	local g = FindBodies("mphys_mbcs_gc", true)
	for i=1,#g do
		RemoveTag(g[i], "mphys_mbcs_gc")
	end
end

function M.postUpdate() end
function M.draw() end

return M
