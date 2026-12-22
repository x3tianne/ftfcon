--[[
ftfcon logging module
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




local log = {}




------------------
-- DEPENDENCIES --
------------------


local util = require("util")




---------------
-- CONSTANTS --
---------------


local style = {
	reset = "\27[0m",
	bold = "\27[1m",

	green = "\27[32m",
	yellow = "\27[33m",
	red = "\27[31m",
}




---------------
-- FUNCTIONS --
---------------


-- RETURNED FUNCTIONS

function log.write(lvl, msg, noprefix)
	lvl = lvl or 0
	if type(lvl) ~= "number" or lvl ~= math.floor(lvl) then
		lvl = 0
	end

	msg = msg or "No message was specified for this log entry"
	msg = tostring(msg)


	if noprefix == nil then
		noprefix = true
	end
	if type(noprefix) ~= "boolean" then
		noprefix = true
	end


	local prefix = "[ftfcon]"
	local stylised_msg = ""
	if not noprefix then
		stylised_msg = stylised_msg .. prefix
	end

	if lvl == 1 then
		stylised_msg = stylised_msg .. style.green .. "[SUCCESS]" .. style.reset .. " "
	elseif lvl == 2 then
		stylised_msg = stylised_msg .. style.yellow .. "[WARNING]" .. style.reset .. " "
	elseif lvl >= 3 then
		stylised_msg = stylised_msg .. style.red .. "[FAILURE]" .. style.reset .. " "
	end
	stylised_msg = stylised_msg .. msg .. style.reset .. "\n"


	if lvl <= 1 then
		io.stdout:write(stylised_msg)
	else
		io.stderr:write(stylised_msg)
	end
end

function log.fail_and_exit(msg, exit_code)
	exit_code = exit_code or util.const.exit_code.gen_err
	if type(exit_code) ~= "number" or exit_code ~= math.floor(exit_code) then
		exit_code = util.const.exit_code.gen_err
	end


	log.write(3, msg)




	os.exit(exit_code)
end




io.stdout:setvbuf("no")
io.stderr:setvbuf("no")




return log
