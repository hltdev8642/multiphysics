---@diagnostic disable: undefined-global
-- Multiphysics options (main menu / mod manager)
-- This UI file is referenced by info.txt <ui>options.lua</ui>
-- It should only use Ui* APIs and registry get/set functions.

local function ensure_defaults()
    -- Delegate to modules by toggling their own init if needed
    if not HasKey("savegame.mod.mphys.prgd.init") then
        -- Lazy init through module on first run in level, but set a marker
        SetBool("savegame.mod.mphys.prgd.init", true)
        SetBool("savegame.mod.mphys.prgd.enable", true)
        SetBool("savegame.mod.mphys.prgd.fps_control", true)
        SetInt("savegame.mod.mphys.prgd.fps_target", 45)
        SetInt("savegame.mod.mphys.prgd.sdf_maxmass", 7)
        SetInt("savegame.mod.mphys.prgd.dbf_distance", 120)
        SetInt("savegame.mod.mphys.prgd.dbf_aggr", 5)
        SetInt("savegame.mod.mphys.prgd.lff_maxmass", 2000)
        SetBool("savegame.mod.mphys.prgd.lights_off", false)
        -- PRGD effects
        SetBool("savegame.mod.mphys.prgd.effects_enable", true)
        SetBool("savegame.mod.mphys.prgd.dust", true)
        SetInt("savegame.mod.mphys.prgd.dust_amt", 30)
        SetBool("savegame.mod.mphys.prgd.explosion", false)
        SetInt("savegame.mod.mphys.prgd.explosion_scale", 6)
        SetBool("savegame.mod.mphys.prgd.fire", false)
        SetInt("savegame.mod.mphys.prgd.fire_chance", 20)
    end
    if not HasKey("savegame.mod.mphys.ibsit.init") then
        SetBool("savegame.mod.mphys.ibsit.init", true)
        SetBool("savegame.mod.mphys.ibsit.enable", true)
        SetInt("savegame.mod.mphys.ibsit.dust_amt", 40)
        SetInt("savegame.mod.mphys.ibsit.wood_size", 100)
        SetInt("savegame.mod.mphys.ibsit.stone_size", 75)
        SetInt("savegame.mod.mphys.ibsit.metal_size", 50)
        SetInt("savegame.mod.mphys.ibsit.momentum", 12)
        SetBool("savegame.mod.mphys.ibsit.collapse_enable", false)
        SetInt("savegame.mod.mphys.ibsit.collapse_strength", 40)
    end
    if not HasKey("savegame.mod.mphys.mbcs.init") then
        SetBool("savegame.mod.mphys.mbcs.init", true)
        SetBool("savegame.mod.mphys.mbcs.enable", true)
        SetInt("savegame.mod.mphys.mbcs.mass", 8)
        SetInt("savegame.mod.mphys.mbcs.fall_distance", 4)
        SetInt("savegame.mod.mphys.mbcs.wood_size", 100)
        SetInt("savegame.mod.mphys.mbcs.stone_size", 75)
        SetInt("savegame.mod.mphys.mbcs.metal_size", 50)
    end
end

local function checkbox(label, key)
    UiPush()
        UiAlign('left middle')
        local on = GetBool(key)
        local w, h = 24, 24
        UiImageBox("common/box-2.png", w, h, 6, 6)
        if on then
            UiTranslate(4, 4)
            UiColor(0.9, 0.9, 0.9)
            UiRect(w-8, h-8)
            UiTranslate(-4, -4)
            UiResetColor()
        end
        UiTranslate(w + 8, 0)
        UiText(label)
        local lw, lh = UiGetItemSize()
        -- Move back to start of row to place a hit area covering checkbox + label
        UiTranslate(-(w + 8), 0)
        local clicked = UiBlankButton(w + 8 + lw, h)
        if clicked then
            SetBool(key, not on)
        end
    UiPop()
    UiTranslate(0, 32)
end

local function slider(label, key, minv, maxv, step)
    step = step or 1
    UiPush()
        UiAlign('left middle')
        UiText(label)
        local textw, texth = UiGetItemSize()
        UiTranslate(260, -texth/2 + 6)
        UiPush()
            UiSliderHoverColorFilter(0.9,0.9,1,1)
            UiSliderThumbSize(16, 24)
            local w = 300
            local v = GetInt(key)
            local nv = math.floor(UiSlider(v, minv, maxv, w)/step)*step
            if nv ~= v then SetInt(key, nv) end
            UiTranslate(w + 10, -6)
            UiText(tostring(GetInt(key)))
        UiPop()
    UiPop()
    UiTranslate(0, 36)
end

function draw()
    UiPush()
        ensure_defaults()
        UiMakeInteractive()
        UiCenter()
        UiMiddle()
        UiWindow(720, 640)
        UiFont('regular.ttf', 26)
        UiText("Multiphysics Settings")
        UiTranslate(0, 16)
        UiImageBox("common/box-6.png", 720, 2, 6, 6)
        UiTranslate(0, 16)

        -- PRGD
        UiText("PRGD")
        UiTranslate(0, 8)
        checkbox("Enable Progressive Destruction", "savegame.mod.mphys.prgd.enable")
        checkbox("FPS-based cleanup", "savegame.mod.mphys.prgd.fps_control")
        slider("Target FPS", "savegame.mod.mphys.prgd.fps_target", 20, 120, 1)
        slider("Cleanup radius", "savegame.mod.mphys.prgd.dbf_distance", 30, 200, 5)
        slider("Cleanup mass max", "savegame.mod.mphys.prgd.lff_maxmass", 100, 10000, 50)
        checkbox("Disable dynamic lights (once)", "savegame.mod.mphys.prgd.lights_off")
    checkbox("Enable PRGD effects", "savegame.mod.mphys.prgd.effects_enable")
    checkbox("Dust on break", "savegame.mod.mphys.prgd.dust")
    slider("Dust amount", "savegame.mod.mphys.prgd.dust_amt", 0, 100, 5)
    checkbox("Explosion on break", "savegame.mod.mphys.prgd.explosion")
    slider("Explosion scale", "savegame.mod.mphys.prgd.explosion_scale", 1, 20, 1)
    checkbox("Spawn fire chance", "savegame.mod.mphys.prgd.fire")
    slider("Fire chance %", "savegame.mod.mphys.prgd.fire_chance", 0, 100, 5)

        -- IBSIT
        UiTranslate(0, 16)
        UiText("IBSIT")
        UiTranslate(0, 8)
        checkbox("Enable Impact-Based SI", "savegame.mod.mphys.ibsit.enable")
        slider("Dust amount", "savegame.mod.mphys.ibsit.dust_amt", 0, 200, 5)
        slider("Wood hole scale", "savegame.mod.mphys.ibsit.wood_size", 0, 200, 5)
        slider("Stone hole scale", "savegame.mod.mphys.ibsit.stone_size", 0, 200, 5)
        slider("Metal hole scale", "savegame.mod.mphys.ibsit.metal_size", 0, 200, 5)
        slider("Momentum threshold (2^x)", "savegame.mod.mphys.ibsit.momentum", 8, 16, 1)
    checkbox("Enable gravity collapse", "savegame.mod.mphys.ibsit.collapse_enable")
    slider("Collapse strength", "savegame.mod.mphys.ibsit.collapse_strength", 0, 100, 5)

        -- MBCS
        UiTranslate(0, 16)
        UiText("MBCS")
        UiTranslate(0, 8)
        checkbox("Enable Mass-Based Collateral", "savegame.mod.mphys.mbcs.enable")
        slider("Mass threshold (2^x)", "savegame.mod.mphys.mbcs.mass", 8, 16, 1)
        slider("Fall distance", "savegame.mod.mphys.mbcs.fall_distance", 1, 16, 1)
        slider("Wood hole scale", "savegame.mod.mphys.mbcs.wood_size", 0, 200, 5)
        slider("Stone hole scale", "savegame.mod.mphys.mbcs.stone_size", 0, 200, 5)
        slider("Metal hole scale", "savegame.mod.mphys.mbcs.metal_size", 0, 200, 5)

        UiTranslate(0, 24)
        UiColor(0.8,0.8,0.8)
        UiText("Settings are saved immediately.")
        UiResetColor()
    UiPop()
end
