class_name AtmosAnswer
## Reads a number the player wrote: "2.9", "2,9 ms" or "140 samples". What can't be read costs nothing.

const UNITS := ["milisegundos", "milisegundo", "muestras", "muestra", "decibelios", "decibelio", "decibeles", "decibel", "milliseconds", "millisecond", "ms", "samples", "sample", "decibels", "db"]


## { value, problem }. "problem" is empty when it could be read.
static func read(text: String) -> Dictionary:
	var s := text.strip_edges().to_lower().replace("−", "-").replace(",", ".")
	for unit in UNITS:
		if s.ends_with(unit):
			s = s.trim_suffix(unit).strip_edges()
			break
	if not RegEx.create_from_string("^[+-]?(\\d+(\\.\\d*)?|\\.\\d+)$").search(s):
		return { "value": 0.0, "problem": "Write this one as a number." }
	return { "value": s.to_float(), "problem": "" }
