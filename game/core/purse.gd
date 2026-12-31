class_name Purse
extends RefCounted
## The player's coin, for every course that is played in a world of its own. It lives with the player, so it's saved with them.

## Gives the player's currency. Asked every time, because loading makes a new player.
var currency : Callable


func _init(where: Callable) -> void:
	currency = where


func amount() -> int:
	return int(currency.call().value_current)


func fill(coin: int) -> void:
	currency.call().value_current = coin


## Adds or takes coin, never going below zero. Returns what actually changed.
func change(by: int) -> int:
	var before := amount()
	fill(maxi(before + by, 0))
	return amount() - before
