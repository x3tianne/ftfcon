--[[
ftfcon fan hardware abstraction module
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




------------------
-- DEPENDENCIES --
------------------


local util = require("util")




---------------
-- VARIABLES --
---------------


local fan = {}
local cfg = {}
local initialised = false
local pwm, enable



---------------
-- FUNCTIONS --
---------------


-- HELPER FUNCTIONS

local function find_pwm()
	if not cfg.fan then
		return nil, "Internal error"
	end


	local hwmon_path = "/sys/class/hwmon"
	local pipe = io.popen("ls -1 " .. hwmon_path)
	if not pipe then
		return nil, "Failed to enumerate " .. hwmon_path
	end

	for entry in pipe:lines() do
		local path = hwmon_path .. "/" .. entry

		local pwm_path = path .. "/pwm" .. cfg.fan.id
		local enable_path = pwm_path .. "_enable"

		local has_pwm = util.read_file(pwm_path)
		local has_enable = util.read_file(enable_path)

		if has_pwm and has_enable then
			return pwm_path
		end
	end




	return nil, "No compatible fan found with ID " .. cfg.fan.id
end


local function set_manual()
	if not enable then
		return nil, "Internal error"
	end




	return util.write_file(enable, 1)
end
local function set_auto()
	if not enable then
		return nil, "Internal error"
	end




	return util.write_file(enable, 5)
end




-- RETURNED FUNCTIONS

function fan.init(cfg_fan_entry)
	if initialised then
		return true
	end


	if not cfg_fan_entry then
		return nil, "No fan configuration was provided"
	end
	cfg.fan = cfg_fan_entry


	local pwm_err
	pwm, pwm_err = find_pwm()
	if not pwm then
		return nil, pwm_err
	end
	enable = pwm .. "_enable"


	initialised = true


	local manual, manual_err = set_manual()
	if not manual then
		return nil, "Couldn't set manual control: " .. manual_err
	end




	return true
end

function fan.set_pwm_pct(pct)
	if not initialised then
		return nil, "Fan module has not been initialised"
	end




	return util.write_file(pwm, 
		math.max(0, math.min(math.ceil(pct * 255 / 100), 255))
	)
end

function fan.release()
	if not initialised then
		return nil, "Fan module has not been initialised"
	end


	local auto, auto_err = set_auto()
	if not auto then
		return nil, "Fan release failed: " .. auto_err
	end


	initialised = false
	cfg = {}
	pwm = nil
	enable = nil




	return true
end




return fan
