class_name Browser
## Whether the game runs in a browser.

## Set by the tests, which run on the desktop.
static var pretend : bool = false


static func here() -> bool:
	return pretend or OS.has_feature("web")
