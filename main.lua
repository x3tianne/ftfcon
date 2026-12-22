--[[
ftfcon main flow
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




------------------
-- DEPENDENCIES --
------------------


local ffi = require("ffi")


local log = require("log")
local util = require("util")


local cfg = require("cfg")


local fan = require("fan")
local gpu = require("gpu")




---------------
-- VARIABLES --
---------------


local last_fan_write = os.time()
local last_gpu_read = os.time()




--------------------------------
-- MAIN FLOW HELPER FUNCTIONS --
--------------------------------


local function init()
	local cfg_ok, cfg_err = cfg.validate()
	if not cfg_ok then
		return false, "Configuration file validation failed: " .. cfg_err, util.const.exit_code.cfg_err
	end


	-- FAN MODULE INITIALISATION


	local fan_ok, fan_err = fan.init(cfg.fan)
	if not fan_ok then
		return false, "Fan module initialisation failed: " .. fan_err, util.const.exit_code.third_party_err
	end


	-- GPU MODULE INITIALISATION

	local gpu_ok, gpu_err = gpu.init(cfg.gpu)
	if not gpu_ok then
		fan.release(true)
		return false, "GPU module initialisation failed: " .. gpu_err, util.const.exit_code.third_party_err
	end




	return true
end


-- SIGNAL HANDLING

local sig_set
local sig_block = 0
local sig_list = {
	terminal_close = 1,
	interrupt = 2,
	terminate = 15,
}

local function signals()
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


	sig_set = ffi.new("sigset_t")

	assert(ffi.C.sigemptyset(sig_set) == 0)
	for _, sig in pairs(sig_list) do
		assert(ffi.C.sigaddset(sig_set, sig) == 0)
	end
	assert(
		ffi.C.sigprocmask(sig_block, sig_set, nil) == 0,
		"Failed to configure signal handling"
	)




	return true
end


-- MAIN FUNCTION

local function calc_pwm_pct(temp)
	if not temp
	or type(temp) ~= "number" 
	or temp == math.huge 
	or temp == -math.huge then
		return 100
	end


	if temp <= cfg.gpu.temp.min then
		return cfg.fan.pwm.min
	end
	if temp >= cfg.gpu.temp.max then
		return cfg.fan.pwm.max
	end


	local temp_range = cfg.gpu.temp.max - cfg.gpu.temp.min
	local pwm_range = cfg.fan.pwm.max - cfg.fan.pwm.min

	local pct = cfg.fan.pwm.min + (
		((temp - cfg.gpu.temp.min) / temp_range) * 
		pwm_range)
	if not cfg.fan.pwm.override then
		pct = math.max(cfg.fan.pwm.min, math.min(cfg.fan.pwm.max, pct))
	end




	return pct
end
local function main()
	local running = true

	local timeout = ffi.new("struct timespec", {
		tv_sec = cfg.polling_interval,
		tv_nsec = 0,
	})


	while running do
		local sig = ffi.C.sigtimedwait(sig_set, nil, timeout)
		local err_no = ffi.errno()
		if sig == sig_list.terminal_close 
		or sig == sig_list.interrupt 
		or sig == sig_list.terminate then
			running = false
			break
		elseif sig == -1 and err_no ~= 4 and err_no ~= 11 then
			return nil, "sigtimedwait() failed: FFI error " .. err_no
		end


		local temp, temp_err = gpu.get_temp()
		local target_pwm
		if temp then
			target_pwm = calc_pwm_pct(temp)
			last_gpu_read = os.time()
		else
			target_pwm = cfg.fan.pwm.max
			log.write(2, "Couldn't get GPU temp: " .. temp_err)
		end
		local pwm, pwm_err = fan.set_pwm_pct(target_pwm)
		if pwm then
			last_fan_write = os.time()
		else
			log.write(2, "Couldn't set fan speed: " .. pwm_err)
		end


		local gpu_dt = os.time() - last_gpu_read
		local fan_dt = os.time() - last_fan_write
		if gpu_dt >= cfg.gpu.timeout then
			return nil, "Last GPU read time exceeds timeout limit"
		end
		if fan_dt >= cfg.fan.timeout then
			return nil, "Last fan write time exceeds timeout limit"
		end
	end




	return true
end


-- STOP FUNCTION

local function stop(force)
	force = force or false
	if type(force) ~= "boolean" then
		force = false
	end


	gpu.release()


	fan.release()




	return true
end




---------------
-- MAIN FLOW --
---------------


local signals_ok, signals_err = signals()
if signals_ok then
	log.write(1, "Signal initialisation [OK]")
else
	log.fail_and_exit("Couldn't set up signals", util.const.exit_code.gen_err)
end


local init_ok, init_err, init_exit_code = init()
if init_ok then
	log.write(1, "Hardware control initialisation [OK]")
	log.write(0, util.program_info.disclaimer_init)
else
	log.fail_and_exit(init_err, init_exit_code)
end


local main_ok, main_err = xpcall(main, debug.traceback)
if not main_ok then
	log.write(3, "Unexpected error in the main loop: " .. tostring(main_err))
end


local stop_ok, stop_err = stop()
if stop_ok then
	log.write(1, "Stopped cleanly")
else
	log.write(2, "Wasn't able to stop cleanly: " .. stop_err)
	stop(true)
	os.exit(util.const.exit_code.unexpected_err)
end



if not main_ok then
	os.exit(util.const.exit_code.unexpected_err)
end




os.exit(0)
