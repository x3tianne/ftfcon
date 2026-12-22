--[[
ftfcon utility module
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




local util = {}




---------------
-- CONSTANTS --
---------------


util.const = {
	fan_control_mode = {
		superio = {
			manual = 1,
			auto = 2,
		},
	},


	exit_code = {
		ok = 0,
		unexpected_err = 1,
		gen_err = 70,
		cfg_err = 78,
		third_party_err = 69,
		rw_err = 74,
	}
}


util.program_info = {
	version = "0.1.0",
	version_long = "Flint",
}
util.program_info.disclaimer = "(c) 2026 https://3tianne.dev"
util.program_info.disclaimer_long = util.program_info.disclaimer .. "\n\nThis work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.\n\nTo view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/"
util.program_info.disclaimer_init = "\n\n-----------------------------------------------------------------------------\n-- ftfcon | A GNU/Linux service to control a PWM fan based on GPU temperature. --\n-----------------------------------------------------------------------------\n\n" .. util.program_info.disclaimer_long .. "\nVersion: " .. util.program_info.version .. " (" .. util.program_info.version_long .. ")\n\n"




-------------------------------
-- GENERAL UTILITY FUNCTIONS --
-------------------------------


-- FILE READ/WRITE

function util.read_file(path)
	if not path then
		return nil, "No file path provided"
	end
	path = tostring(path)


	local file, file_err = io.open(path, "r")
	if not file then
		return nil, "Unable to open " .. path .. ": " .. file_err
	end


	local file_contents = file:read("*a")
	file:close()
	if not file_contents then
		return nil, "Unable to read file " .. path
	end




	return file_contents:match("^%s*(.-)%s*$")
end
function util.write_file(path, value)
	if not path then
		return nil, "No file path provided"
	end
	path = tostring(path)

	if not value then
		value = ""
	end
	value = tostring(value)


	local file, file_err = io.open(path, "w")
	if not file then
		return nil, "Unable to open " .. path .. ": " .. file_err
	end


	local write, write_err = file:write(value, "\n")
	if not write then
		return nil, "Unable to write to " .. path .. ": " .. write_err
	end


	local close, close_err = file:close()
	if not close then
		return nil, "Unable to close " .. path .. ": " .. close_err
	end
	



	return true
end
function util.is_writeable(path)
	if not path then
		return nil, "No file path provided"
	end
	path = tostring(path)


	local file, file_err = io.open(path, "r+")
	if not file then
		return nil, "Unable to open " .. path .. ": " .. file_err
	end


	local close, close_err = file:close()
	if not close then
		return nil, "Unable to close " .. path .. ": " .. close_err
	end




	return true
end


-- TYPE CHECKING

function util.is_int(x)
	return type(x) == "number"
	and x ~= math.huge
	and x ~= -math.huge
	and x == math.floor(x)
end




return util
