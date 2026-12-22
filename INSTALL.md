# Installation


## Prerequisites

1. Ensure LuaJIT is installed and note the location of its executable: `command -v luajit`

2. Ensure an up-to-date NVIDIA driver is installed: `command -v nvidia-smi`


## Download & Configuration

3. Download the project files and place them in a suitable location such as `/opt/ftfcon`

4. Identify which GPU ID you want to read the temperature from; if you only have one GPU this will usually be GPU 0, but run `nvidia-smi` to check

5. Identify which hwmon PWM fan number you want to control; this is a little fidgety:

	1. Identify the hwmon entry for your motherboard's fan control/IO chip. You can run the following Bash script in your terminal:

	```bash
	#!/bin/bash




	for entry in /sys/class/hwmon/hwmon*; do
		[[ -d "$entry" ]] || continue

		if [[ -f "$entry/pwm1" && -f "$entry/pwm1_enable" ]]; then
			echo
			echo "Fan/IO controller found: $entry"
			echo "Cbip name: $(cat "$entry/name")"
			echo
		fi
	done
	```

	2. To establish which hwmon fan number corresponds to which physical fan, you'll need to go through each fan and manually set it to 100%.<br><br>Note that the fan number printed on the motherboard, eg. "Chassis Fan 1", usually doesn't match up with the hwmon fan number; you'll have to sit next to your system and look/listen/feel for which fan is spinning up/down.<br><br>You can use the following Bash code to manually set a fan to 100%, wait 5 seconds, and then set it back to automatic:

	```bash
	#!/bin/bash




	# INCREASE pwm_fan_no BY 1 AT A TIME; if the correct fan spins up, note its number
	pwm_fan_no=1

	# SET controller TO YOUR FAN CONTROL/IO hwmon PATH AS PER THE LAST SECTION
	controller="/sys/class/hwmon/hwmonX"


	pwm_path="${controller}/pwm${pwm_fan_no}"
	enable_path="${pwm_path}_enable"


	original_enable=$(cat "$enable_path") || exit 1

	echo 1 > "$enable_path" || exit 1

	echo 255 > "$pwm_path" || {
	    echo "$original_enable" > "$enable_path"
	    exit 1
	}

	sleep 5

	echo "$original_enable" > "$enable_path"
	```

6. Open [cfg.lua](cfg.lua) in a text editor and make the required changes (ie. GPU ID and fan ID)


## Carry out test run

7. Open a root terminal session (`sudo -i`) and run `main.lua` once to check configuration is correct and that the script initialises successfully; if there are no errors in the terminal, exit with Ctrl + C


## Set up systemd service

8. Create and edit ftfcon's systemd service; run `sudo nano /etc/systemd/system/ftfcon.service`, paste the below and make the required changes (ie. WorkingDirectory and ExecStart)

```
[Unit]
Description=ftfcon - A GNU/Linux service to control a PWM fan based on GPU temperatur>

[Service]
Type=simple

# SET THIS TO FTFCON'S INSTALL LOCATION
WorkingDirectory=/opt/ftfcon

# SET THIS TO YOUR LUAJIT EXECUTABLE LOCATION
# FOLLOWED BY main.lua
ExecStart=/usr/bin/luajit main.lua

User=root

Restart=on-failure
RestartSec=10

KillSignal=SIGTERM
TimeoutStopSec=30

[Install]
WantedBy=multi-user.target
```

9. Reload systemd's service definitions; run `sudo systemctl daemon-reload`


## Start systemd service

10. Enabable and start ftfcon; run `sudo systemctl enable -now ftfcon`

11. Check ftfcon is running correctly; run `systemctl status ftfcon` (should show as Enabled and Active with a splash screen/license message in the journal)
