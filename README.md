# ftfcon

A GNU/Linux service to control a PWM fan based on GPU temperature.


> [!WARNING]
> Improper setup could lead to hardware damage, such as damage to a fan (eg. due to incorrect speed/power settings) or to the GPU itself (eg. due to inadequate cooling).
> As per the license, this program is provided as-is and without warranty. Although every effort has been made to ensure this program fails cleanly/safely, this can't be guaranteed.
> You should check that the program is running properly before giving work to the GPU.


## Overview

ftfcon runs as a systemd-managed service that controls a motherboard-connected PWM fan based on GPU temperature.

It's designed primarily for home servers and workstations using passively-cooled data centre-style GPUs like the Nvidia Tesla P40 (ie. GPUs without built-in fans) where the motherboard does not support using GPU temperature as a fan control source.


![](https://3tianne.dev/wp-content/uploads/2026/12/P40-Adapter.png)


## Why ftfcon? (Features)

* **Lightweight and headless:** No unnecessary GUI, web interface, dashboard or management layers
* **Single purpose:** Some alternatives have similar capabilities, but are part of broader, multi-source, multi-fan control software that you might not need
* **systemd integration:** Automatic startup, `systemctl` service management (manual start/stop/reload etc.)
* **Simple configuration:** Configure GPU selection, PWM channel, target temperatures and fan speed limits in a single config file
  * Configurable target minimum (ie. "idle") and maximum (ie. "under load") GPU temperatures
  * Configurable minimum and maximum fan speeds
  * Configurable polling interval
* **Fail-safe:** If GPU temperature monitoring or fan control fails, ftfcon stops and restores automatic motherboard fan control
* **Set-and-forget:** No ongoing monitoring or configuration needed; install, configure, and let it run in the background


## Compatibility TL;DR

For more information see [Compatibility](#compatibility)

| Component             | Requirement                                                                  |
|-----------------------|------------------------------------------------------------------------------|
| OS/architecture       | GNU/Linux x86-64                                                             |
| GPU type              | NVIDIA                                                                       |
| Fan control/IO driver | Writable PWM controls exposed via hwmon                                      |
| Dependencies          | LuaJIT 2.1, up-to-date NVIDIA drivers (including the NVML library)           |


## Installation TL;DR

A detailed guide is available at [INSTALL.md](INSTALL.md).

1. Ensure system compatability; install prerequisites (LuaJIT, NVIDIA drivers including NVML) if needed

2. Download project files and place in a suitable location, eg. `/opt/ftfcon`

3. Make required changes to [cfg.lua](cfg.lua), ie. GPU ID and hwmon PWM fan number

4. Run [main.lua](main.lua) once to check compatability (need to run in a root terminal session, sudo causes strange behaviour)

5. Create systemd service file (template in [INSTALL.md](INSTALL.md))

6. Reload systemctl daemon, enable & start via systemctl

7. Check systemctl status; if successful should show splash screen in journal


<a id="compatibility"></a>
## Compatibility (long version)

Core functionality relies on custom C declarations accessed via LuaJIT's FFI. These were written for GNU/Linux x86-64 systems using glibc. I can't guarantee compatability with other architectures/ABIs.

Only NVIDIA GPUs are supported at present, although I plan to include AMD in the very near future.

Fan control/IO driver needs to expose writable PWM fan controls via hwmon; many common drivers, such as nct6775, do this.

Requires LuaJIT and up-to-date NVIDIA drivers (including the NVML library).


## Planned Updates

* AMD GPU support
* Install/configuration script
* Better reporting/warning


## License

(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
