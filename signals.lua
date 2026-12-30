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

	int errno;
]]


local util = require("util")




---------------
-- VARIABLES --
---------------


local signals = {
	sig_set = nil,
}
local initialised = false




---------------
-- FUNCTIONS --
---------------


-- RETURNED FUNCTIONS

function signals.init()
	if initialised then
		return true
	end


	signals.sig_set = ffi.new("sigset_t")

	if ffi.C.sigemptyset(signals.sig_set) ~= 0 then
		return false, "sigemptyset() failed"
	end
	for sig_desc, sig_num in pairs(util.const.signals_list) do
		if ffi.C.sigaddset(signals.sig_set, sig_num) ~= 0 then
			return false, "sigaddset() failed to add signal " .. sig_desc .. "(" .. sig_num .. ")"
		end
	end

	if ffi.C.sigprocmask(1, signals.sig_set, nil) ~= 0 then
		return false, "sigprocmask() failed"
	end


	initialised = true




	return true
end

function signals.release()	
	if not initialised then
		return true
	end


	signals.sig_set = ffi.new("sigset_t")

	if ffi.C.sigemptyset(signals.sig_set) ~= 0 then
		return false, "sigemptyset() failed"
	end

	local unblock = 2
	if ffi.C.sigprocmask(unblock, signals.sig_set, nil) ~= 0 then
		return false, "sigprocmask() failed"
	end


	initialised = false
	signals.sig_set = nil




	return true
end




return signals
