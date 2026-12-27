--[[
ftfcon signals abstraction module
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




------------------
-- DEPENDENCIES --
------------------


local ffi = require("ffi")
ffi.cdef[[
	typedef struct {
		unsigned long __val[16];
	} sigset_t;

	struct timespec {
		long tv_sec;
		long tv_nsec;
	};

	int sigemptyset(sigset_t *set);
	int sigaddset(sigset_t *set, int signum);
	int sigprocmask(int how, const sigset_t *set, sigset_t *oldset);

	int sigtimedwait(
		const sigset_t *set,
		void *info,
		const struct timespec *timeout
	);
]]


local util = require("util")




---------------
-- VARIABLES --
---------------


local signals = {}
local initialised = false




---------------
-- FUNCTIONS --
---------------


-- RETURNED FUNCTIONS

function signals.init()
	if initialised then
		return true
	end


	local sig_set = ffi.new("sigset_t")
	local sig_block = 0
	local sig_list = {
		
	}

	if ffi.C.sigemptyset(sig_set) ~= 0 then
		return false, "sigemptyset() failed"
	end
	for sig_desc, sig_num in pairs(util.signals_list) do
		if ffi.C.sigaddset(sig_set, sig_num) ~= 0 then
			return false, "sigaddset() failed to add signal " .. sig_desc .. "(" .. sig_num .. ")"
		end
	end
	if ffi.C.sigprocmask(sig_block, sig_set, nil) ~= 0 then
		return false, "sigprocmask() failed to set up signal blocking"
	end




	return true
end




return signals