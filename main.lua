-- Multiphysics: Combined PRGD + IBSIT + MBCS
-- Teardown Lua 5.1
-- Avoid globals where possible; module-style tables for features

-- Imports from local modules (relative to mod root)
local prgd = require("src.modules.prgd")
local ibsit = require("src.modules.ibsit")
local mbcs = require("src.modules.mbcs")
local ui = require("src.ui.pause")

local M = {}

-- Contract:
-- - init(): seed settings if missing, initialize subsystems
-- - tick(dt): cheap per-frame work, handle inputs, pause buttons
-- - update(dt): fixed-step logic for physics-sensitive computations
-- - draw(): 2D overlay only
-- - render(dt): pre-draw visuals (unused)
-- - postUpdate(): after-physics accounting

function init()
	prgd.init()
	ibsit.init()
	mbcs.init()
end

function tick(dt)
	-- Pause menu toggles for each subsystem
	ui.tick()
	prgd.tick(dt)
	ibsit.tick(dt)
	mbcs.tick(dt)
end

function update(dt)
	prgd.update(dt)
	ibsit.update(dt)
	mbcs.update(dt)
end

function draw()
	prgd.draw()
	-- Pause overlay UI
	ui.draw()
end

function render(dt)
	-- no-op
end

function postUpdate()
	prgd.postUpdate()
	ibsit.postUpdate()
	mbcs.postUpdate()
end

return M
