---@diagnostic disable: undefined-global
-- Pause menu UI helper
-- Provides PauseMenuButton entries and a minimal overlay to tweak a few settings while paused.

local UI = {}

local show_overlay = false

local function button(label, action)
    UiPush()
        local w, h = 280, 34
        UiButtonImageBox("common/box-4.png", 12, 12)
        if UiTextButton(label, w, h) then action() end
    UiPop()
    UiTranslate(0, 40)
end

local function overlay()
    UiPush()
        UiMakeInteractive()
        UiAlign('left top')
        UiTranslate(40, 120)
        UiFont('regular.ttf', 26)
        UiColor(0,0,0,0.6)
        UiImageBox('common/box-6.png', 420, 260, 10, 10)
        UiColor(1,1,1,1)
        UiTranslate(16, 16)
        UiText('Multiphysics (pause)')
        UiTranslate(0, 12)
        UiImageBox('common/box-6.png', 388, 2, 6, 6)
        UiTranslate(0, 16)

        -- Quick toggles
        button("Toggle PRGD: " .. tostring(GetBool('savegame.mod.mphys.prgd.enable')), function()
            SetBool('savegame.mod.mphys.prgd.enable', not GetBool('savegame.mod.mphys.prgd.enable'))
        end)
        button("Toggle IBSIT: " .. tostring(GetBool('savegame.mod.mphys.ibsit.enable')), function()
            SetBool('savegame.mod.mphys.ibsit.enable', not GetBool('savegame.mod.mphys.ibsit.enable'))
        end)
        button("Toggle MBCS: " .. tostring(GetBool('savegame.mod.mphys.mbcs.enable')), function()
            SetBool('savegame.mod.mphys.mbcs.enable', not GetBool('savegame.mod.mphys.mbcs.enable'))
        end)

        UiTranslate(0, 6)
        UiText('PRGD effects:')
        button("Dust: " .. tostring(GetBool('savegame.mod.mphys.prgd.dust')), function()
            SetBool('savegame.mod.mphys.prgd.dust', not GetBool('savegame.mod.mphys.prgd.dust'))
        end)
        button("Explosion: " .. tostring(GetBool('savegame.mod.mphys.prgd.explosion')), function()
            SetBool('savegame.mod.mphys.prgd.explosion', not GetBool('savegame.mod.mphys.prgd.explosion'))
        end)
        button("Fire: " .. tostring(GetBool('savegame.mod.mphys.prgd.fire')), function()
            SetBool('savegame.mod.mphys.prgd.fire', not GetBool('savegame.mod.mphys.prgd.fire'))
        end)

        UiTranslate(0, 6)
        UiText('IBSIT collapse:')
        button("Collapse: " .. tostring(GetBool('savegame.mod.mphys.ibsit.collapse_enable')), function()
            SetBool('savegame.mod.mphys.ibsit.collapse_enable', not GetBool('savegame.mod.mphys.ibsit.collapse_enable'))
        end)
        UiTranslate(0, 4)
        UiText('Collapse strength: ' .. tostring(GetInt('savegame.mod.mphys.ibsit.collapse_strength')))
        UiTranslate(0, 4)
        UiPush()
            UiSliderThumbSize(16, 24)
            local sv = GetInt('savegame.mod.mphys.ibsit.collapse_strength')
            sv = UiSlider(sv, 0, 100, 300)
            SetInt('savegame.mod.mphys.ibsit.collapse_strength', math.floor(sv))
        UiPop()

        UiTranslate(0, 10)
        UiText("FPS target: " .. tostring(GetInt('savegame.mod.mphys.prgd.fps_target')))
        UiTranslate(0, 6)
        UiPush()
            UiSliderThumbSize(16, 24)
            local v = GetInt('savegame.mod.mphys.prgd.fps_target')
            v = UiSlider(v, 20, 120, 300)
            SetInt('savegame.mod.mphys.prgd.fps_target', math.floor(v))
        UiPop()

        UiTranslate(0, 16)
        if UiTextButton('Close', 120, 34) then
            show_overlay = false
        end
    UiPop()
end

function UI.tick()
    -- Add a button to the pause menu bottom bar; clicking toggles our overlay
    if PauseMenuButton("Multiphysics") then
        show_overlay = not show_overlay
    end
end

function UI.draw()
    if show_overlay then overlay() end
end

return UI
