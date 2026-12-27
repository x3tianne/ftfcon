--[[
ftfcon config module
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




----------------------------------------------------
-- CONFIG - stop ftfcon before making any changes --
----------------------------------------------------


local cfg = {
	-- GPU CONFIG

	gpu = {
		id = 0,

		timeout = 30,
		temp = {
			min = 20,
			max = 60,
		},
	},




	-- FAN CONFIG

	fan = {
		id = 4,

		timeout = 30,
		pwm = {
			min = 40,
			max = 100,
		},

		fallback_mode = 5,
	},




	-- MAIN LOOP CONFIG

	polling_interval = 10,
}




------------------
-- DEPENDENCIES --
------------------


local util = require("util")




---------------
-- FUNCTIONS --
---------------


-- RETURNED FUNCTIONS

function cfg.validate()
	-- STRUCTURE VALIDATION

	if type(cfg) ~= "table" then
		return nil, "cfg.lua must return a table"
	end

	if type(cfg.gpu) ~= "table" then
		return nil, "Invalid field (cfg.gpu must be a table)"
	end
	if type(cfg.gpu.temp) ~= "table" then
		return nil, "Invalid field (cfg.gpu.temp must be a table)"
	end

	if type(cfg.fan) ~= "table" then
		return nil, "Invalid field (cfg.fan must be a table)"
	end
	if type(cfg.fan.pwm) ~= "table" then
		return nil, "Invalid field (cfg.fan.pwm must be a table)"
	end




	-- GENERAL CONFIG VALIDATION

	-- cfg.polling_interval
	if cfg.polling_interval == nil then
		return nil, "Missing field (cfg.polling_interval = [int])"
	end
	if not util.is_int(cfg.polling_interval) then
		return nil, "Invalid field (cfg.polling_interval must be a non-huge integer)"
	end
	if cfg.polling_interval < 1 then
		return nil, "Invalid field (cfg.polling_interval must be >= 1)"
	end
	if cfg.polling_interval > 60 then
		return nil, "Invalid field (cfg.polling_interval must be <= 60; manually change this in cfg.validate() at your own risk!)"
	end




	-- GPU CONFIG VALIDATION

	-- cfg.gpu.timeout
	if cfg.gpu.timeout == nil then
		return nil, "Missing field (cfg.gpu.timeout)"
	end
	if not util.is_int(cfg.gpu.timeout) or cfg.gpu.timeout < 0 then
		return nil, "Invalid field (cfg.gpu.timeout must be a non-huge, non-negative integer)"
	end
	if cfg.gpu.timeout <= cfg.polling_interval then
		return nil, "Invalid field (cfg.gpu.timeout must be > cfg.polling_interval)"
	end

	cfg.gpu.timeout_override = cfg.gpu.timeout_override or false
	if type(cfg.gpu.timeout_override) ~= "boolean" then
		return nil, "Invalid field (cfg.gpu.timeout_override must be a boolean)"
	end
	if not cfg.gpu.timeout_override and cfg.gpu.timeout > 30 then
		return nil, "Invalid field (cfg.gpu.timeout must be <= 30; this safety feature can be disabled by setting gpu.timeout_override = true in cfg.lua)"
	end


	-- cfg.gpu.id
	if cfg.gpu.id == nil then
		return nil, "Missing field (cfg.gpu.id)"
	end
	if not util.is_int(cfg.gpu.id) or cfg.gpu.id < 0 then
		return nil, "Invalid field (cfg.gpu.id must be a non-huge, non-negative integer)"
	end


	-- cfg.gpu.temp
	if cfg.gpu.temp.min == nil then
		return nil, "Missing field (cfg.gpu.temp.min)"
	end
	if cfg.gpu.temp.max == nil then
		return nil, "Missing  field (cfg.gpu.temp.max)"
	end

	if not util.is_int(cfg.gpu.temp.min) or cfg.gpu.temp.min < 0 then
		return nil, "Invalid field (cfg.gpu.temp.min must be a non-huge, non-negative integer)"
	end
	if not util.is_int(cfg.gpu.temp.max) or cfg.gpu.temp.max < 0 then
		return nil, "Invalid field (cfg.gpu.temp.max must be a non-huge, non-negative integer)"
	end

	if cfg.gpu.temp.min >= cfg.gpu.temp.max then
		return nil, "Invalid fields (cfg.gpu.temp.min must be < cfg.gpu.temp.max)"
	end

	cfg.gpu.temp_override = cfg.gpu.temp_override or false
	if type(cfg.gpu.temp_override) ~= "boolean" then
		return nil, "Invalid field (cfg.gpu.temp_override must be a boolean)"
	end
	if not cfg.gpu.temp_override then
		if cfg.gpu.temp.min < 20 then
			return nil, "Invalid field (cfg.gpu.temp.min must be >= 20; this safety feature can be disabled by setting gpu.temp_override = true in cfg.lua)"
		end

		if cfg.gpu.temp.max > 80 then
			return nil, "Invalid field (cfg.gpu.temp.max must be <= 80; this safety feature can be disabled by setting gpu.temp_override = true in cfg.lua)"
		end
	end


	-- FAN CONFIG VALIDATION

	-- cfg.fan.timeout
	if cfg.fan.timeout == nil then
		return nil, "Missing field (cfg.fan.timeout)"
	end
	if not util.is_int(cfg.fan.timeout) or cfg.fan.timeout <= 0 then
		return nil, "Invalid field (cfg.fan.timeout must be a non-huge, non-negative integer)"
	end
	if cfg.fan.timeout <= cfg.polling_interval then
		return nil, "Invalid field (cfg.fan.timeout must be > cfg.polling_interval)"
	end

	cfg.fan.timeout_override = cfg.fan.timeout_override or false
	if type(cfg.fan.timeout_override) ~= "boolean" then
		return nil, "Invalid field (cfg.fan.timeout_override must be a boolean)"
	end
	if not cfg.fan.timeout_override and cfg.fan.timeout > 30 then
		return nil, "Invalid field (cfg.fan.timeout must be <= 30; this safety feature can be disabled by setting fan.timeout_override = true in cfg.lua)"
	end


	-- cfg.fan.id
	if cfg.fan.id == nil then
		return nil, "Missing field (cfg.fan.id)"
	end
	if not util.is_int(cfg.fan.id) or cfg.fan.id < 0 then
		return nil, "Invalid field (cfg.fan.id must be a non-huge, non-negative integer)"
	end


	-- cfg.fan.pwm
	if cfg.fan.pwm.min == nil then
		return nil, "Missing field (cfg.fan.pwm.min)"
	end
	if cfg.fan.pwm.max == nil then
		return nil, "Missing field (cfg.fan.pwm.max)"
	end

	if not util.is_int(cfg.fan.pwm.min) then
		return nil, "Invalid field (cfg.fan.pwm.min must be a non-huge integer)"
	end
	if not util.is_int(cfg.fan.pwm.max) then
		return nil, "Invalid field (cfg.fan.pwm.max must be a non-huge integer)"
	end

	if cfg.fan.pwm.min >= cfg.fan.pwm.max then
		return nil, "Invalid field (cfg.fan.pwm.min must be < cfg.fan.pwm.max)"
	end

	cfg.fan.pwm_override = cfg.fan.pwm_override or false
	if type(cfg.fan.pwm_override) ~= "boolean" then
		return nil, "Invalid field (cfg.fan.pwm_override must be a boolean)"
	end
	if not cfg.fan.pwm_override then
		if cfg.fan.pwm.min < 40 then
			return nil, "Invalid field (cfg.fan.pwm.min must be >= 40; this safety feature can be disabled by setting fan.pwm_override = true in cfg.lua, but note that PWM fans can behave unpredictably and/or fail when set to less than 40% power)"
		end

		if cfg.fan.pwm.max > 100 then
			return nil, "Invalid field (cfg.fan.pwm.max must be <= 100; this safety feature can be disabled by setting fan.pwm_override = true in cfg.lua, but note that PWM fans can behave unpredictably and/or fail when set to greater than 100% power)"
		end
	end


	-- FAN FALLBACK MODE VALIDATION/SETUP

	if cfg.fan.fallback_mode ~= nil then
		if not util.is_int(cfg.fan.fallback_mode) then
			return nil, "Invalid field (cfg.fan.fallback_mode must be an integer)"
		end
	else
		cfg.fan.fallback_mode = util.const.fan_control_mode.auto
	end




	return true
end




return cfg
