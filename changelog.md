# Changelog


## 0.1.X Flint

### 0.1.0

* Initial release

### 0.1.1

* **main.lua:**
  * **Fixed** `calc_pwm_pct()`, which incorrectly read `cfg.fan.pwm.override` instead of `cfg.fan.pwm_override`.
  * **Removed** the `force` argument for `stop()`, which was never implemented.
* **log.lua:**
  * **Removed** the `noprefix` argument for `log.write()`, which was never implemented; ftfcon has no dependencies and thus journal entries will always originate from ftfcon itself, meaning prefixes aren't necessary for now.
* **cfg.lua:**
  * **Fixed** the validation error message for `cfg.fan.pwm.max`, which had a typo.
  * **Fixed** the validation error message for `cfg.polling_interval`, which had previously incorrectly instructed the user to change a value in util.lua instead of cfg.lua.
  * **Improved** the validation for `cfg.fan.fallback_mode`, which now defaults to `util.const.fan_control_mode.auto` if not set by the user.
* **fan.lua**
  * **Improved** `fan.init()` and `fan.release()`, which used magic numbers 1 (manual) and 5 (auto). Replaced with constants from `util.const`.
  * **Improved** `fan.find_pwm()`, which now checks that the PWM file it finds is writeable and returns an error if not.
  * **Improved** `fan.release()`, which now restores automatic fan control based on the user's configuration; previously, `cfg.fan.fallback_mode` was defined and validated but never used and `fan.release()` used magic numbers.
  * **Removed** the `set_manual()` and `set_auto()` functions, which currently don't improve function or readability. May need to be re-implemented in future as hardware support broadens.
