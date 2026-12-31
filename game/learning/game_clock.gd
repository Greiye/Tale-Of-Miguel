class_name GameClock
extends RefCounted
## The real clock. Tests hand the schedule a clock of their own, so they can move time.

## Seconds since 1970.
func now() -> int:
	return int(Time.get_unix_time_from_system())


## Minutes between local time and UTC.
func bias() -> int:
	return Time.get_time_zone_from_system().bias


## Number of the local calendar day. It goes up by one at midnight.
func today() -> int:
	return floori((now() + bias() * 60) / 86400.0)
