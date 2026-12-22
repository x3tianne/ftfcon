--[[
ftfcon GPU abstraction module
(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
]]




------------------
-- DEPENDENCIES --
------------------


local ffi = require("ffi")
ffi.cdef[[
	typedef struct nvmlDevice_st* nvmlDevice_t;
	typedef int nvmlReturn_t;

	typedef enum {
		NVML_TEMPERATURE_GPU = 0
	} nvmlTemperatureSensors_t;

	nvmlReturn_t nvmlInit_v2(void);
	nvmlReturn_t nvmlShutdown(void);

	nvmlReturn_t nvmlDeviceGetHandleByIndex_v2(
		unsigned int index,
		nvmlDevice_t* device
	);

	nvmlReturn_t nvmlDeviceGetTemperature(
		nvmlDevice_t device,
		nvmlTemperatureSensors_t sensor,
		unsigned int* temperature
	);

	const char* nvmlErrorString(nvmlReturn_t result);
]]




---------------
-- VARIABLES --
---------------


local gpu = {}
local cfg = {}
local initialised = false


local nvml
local device




---------------
-- FUNCTIONS --
---------------


-- HELPER FUNCTIONS

local function get_nvml_error_string(code)
	local msg = nvml.nvmlErrorString(code)

	if msg == nil then
		return "NVML error code " .. tostring(code)
	end




	return ffi.string(msg)
end





-- RETURNED FUNCTIONS

function gpu.init(cfg_gpu_entry)
	if initialised then
		return true
	end


	if not cfg_gpu_entry then
		return nil, "No GPU configuration was provided"
	end
	cfg.gpu = cfg_gpu_entry


	local nvml_ok, nvml_lib = pcall(ffi.load, "libnvidia-ml.so.1")
	if not nvml_ok then
		return nil, "Unable to load library NVML:\n" .. tostring(nvml_lib)
	end
	nvml = nvml_lib


	local nvml_init = nvml.nvmlInit_v2()
	if nvml_init ~= 0 then
		return nil, "NVML initialisation failed:\n" .. get_nvml_error_string(nvml_init)
	end

	local handle = ffi.new("nvmlDevice_t[1]")

	nvml_init = nvml.nvmlDeviceGetHandleByIndex_v2(cfg.gpu.id, handle)

	if nvml_init ~= 0 then
		nvml.nvmlShutdown()

		return nil, "NVML was unable to locate GPU ID " .. cfg.gpu.id .. ":\n" .. get_nvml_error_string(nvml_init)
	end


	device = handle[0]


	initialised = true




	return true
end

function gpu.get_temp()
	if not initialised then
		return nil, "GPU module has not been initialised"
	end


	local temp = ffi.new("unsigned int[1]")
	local query = nvml.nvmlDeviceGetTemperature(device, 0, temp)

	if query ~= 0 then
		return nil, "NVML failed to get GPU temperature:\n" .. get_nvml_error_string(query)
	end




	return tonumber(temp[0])
end

function gpu.release()
	if not initialised then
		return nil, "GPU module has not been initialised"
	end


	local release = nvml.nvmlShutdown()

	if release ~= 0 then
		return nil, "NVML release failed:\n" .. get_nvml_error_string(release)
	end

	initialised = false
	device = nil
	



	return true
end




return gpu
