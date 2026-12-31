extends GameClock
## A clock the tests can move.

const DAY := 86400
var seconds : int = 1798480800 # 2026-12-28 18:00 UTC


func now() -> int:
	return seconds


func bias() -> int:
	return 0
