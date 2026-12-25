# ftfcon

A GNU/Linux service to control a PWM fan based on GPU temperature.


> [!WARNING]
> Improper setup could lead to hardware damage, such as damage to a fan (eg. due to incorrect speed/power settings) or to the GPU itself (eg. due to inadequate cooling).
> As per the license, this program is provided as-is and without warranty. Although every effort has been made to ensure this program fails cleanly/safely, this can't be guaranteed.
> You should check that the program is running properly before giving work to the GPU.


## Overview

**Use case:** You have a data centre-style GPU like the NVIDIA Tesla P40 that you're cooling with an external fan. Home servers, local training/inference of LLMs, rendering, etc.

Forced air-cooled (ie. enterprise-grade/data centre) GPUs like the P40 don't come with built-in fans, and so home use generally requires fitting an aftermarket fan powered via the motherboard's fan pins.

My home server's motherboard doesn't support external temperature sources, and so I had no way to control the speed of the fan based on GPU temperature. I made ftfcon to fill that gap.


## Features

* Full systemctl functionality; automatic startup, manual start/stop/reload, etc. via systemctl
* Configurable target minimum (ie. "idle") and maximum (ie. "under load") GPU temperatures
* Configurable minimum and maximum fan speeds
* Configurable polling interval
* Failsafe measures; ftfcon stops itself and reverts the fan to automatic motherboard control if it can't read GPU temperature or control fan speed


## Compatibility TL;DR

For more information see [Compatibility](#compatibility)

* **Architecture:** GNU/Linux x86-64
* **GPU type:** NVIDIA
* **Fan control/IO driver:** Any that expose writeable PWM fan controls via hwmon (most commonly nct6775)
* **Dependencies:** LuaJIT 2.1, up-to-date NVIDIA drivers (including the NVML library)


## Installation

A detailed guide is available at [INSTALL.md](INSTALL.md).

1. Ensure system compatability and install prerequisites (LuaJIT, NVIDIA drivers including NVML)

2. Download project files and place in a suitable location eg. `/opt/ftfcon`

3. Make required changes to [cfg.lua](cfg.lua), ie. GPU ID and hwmon PWM fan number

4. Run [main.lua](main.lua) once to check compatability (need to run in a root terminal session, sudo causes strange behaviour)

5. Create systemd service file (template service file in [INSTALL.md](INSTALL.md))

6. Reload systemctl daemon, enable ftfcon service, enable & start via systemctl

7. Check systemctl status; if successful should show splash screen in journal


<a id="compatibility"></a>
## Compatibility (long version)

Core functionality relies on custom C declarations accessed via LuaJIT's FFI. These were written for GNU/Linux x86-64 systems using glibc. I can't guarantee compatability with other architectures/ABIs.

Only NVIDIA GPUs are supported at present, although I plan to include AMD in the very near future.

Fan control/IO driver needs to expose writeable PWM fan controls via hwmon; many common drivers, such as nct6775, do this.

Requires LuaJIT and up-to-date NVIDIA drivers (including the NVML library).


## Planned Updates

**Definitely**
* AMD GPU support
* Install/configuration script

**Maybe**
* Configurable curves
* Better reporting/warning


## License

(c) 2026 https://3tianne.dev

This work is licensed under Creative Commons Attribution-ShareAlike 4.0 International.

To view a copy of the license, visit https://creativecommons.org/licenses/by-sa/4.0/
