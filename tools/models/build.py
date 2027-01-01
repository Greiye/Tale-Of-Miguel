"""Builds the models in *.marmor with Marmor (https://github.com/AndreaDev3D/Marmor, "npx marmor-3d"): build.py <command...>
A list "[... for ... in ...]" is written out here, because Marmor only exports parts with a name of their own."""
import json, pathlib, re, struct, subprocess, sys, tempfile
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import pack

here = pathlib.Path(__file__).resolve().parent
made = here.parents[1] / "game/art/made"


def spread(line):
	name, body = line.split(" = ", 1)
	if not body.startswith("[") or " for " not in body:
		return [(name + str(i), one) for i, one in enumerate(top(body[1:-1]))] if body.startswith("[") else [(name, body)]
	depth, cut = 0, 0
	for i, c in enumerate(body):
		depth += c in "([{"
		depth -= c in ")]}"
		if depth == 1 and body.startswith(" for ", i):
			cut = i
			break
	tail = body[cut:-1]
	names = sorted(set(re.findall(r"[a-z]\w*", ",".join(re.findall(r" for (.*?) in ", tail)))))
	found = eval("[dict(%s)%s]" % (", ".join(f"{n}={n}" for n in names), tail))
	wanted = re.compile(r'(?<!["\w])(%s)(?!["\w=])' % "|".join(names))
	return [(name + str(i), wanted.sub(lambda m: json.dumps(v[m[1]]) if isinstance(v[m[1]], str) else "(%s)" % (v[m[1]],) if not isinstance(v[m[1]], tuple) else str(v[m[1]]), body[1:cut])) for i, v in enumerate(found)]


def top(text):
	parts, depth, last = [], 0, 0
	for i, c in enumerate(text):
		depth += c in "([{"
		depth -= c in ")]}"
		if c == "," and depth == 0:
			parts.append(text[last:i])
			last = i + 1
	return parts + [text[last:]]


def read(path):
	data = pathlib.Path(path).read_bytes()
	size = struct.unpack("<I", data[12:16])[0]
	doc, raw = json.loads(data[20:20 + size]), data[28 + size:]
	kinds = {5121: "B", 5123: "H", 5125: "I", 5126: "f"}

	def values(i):
		a = doc["accessors"][i]
		view = doc["bufferViews"][a["bufferView"]]
		n = pack.PARTS[a["type"]]
		step = view.get("byteStride", n * pack.SIZE[a["componentType"]])
		at = view.get("byteOffset", 0) + a.get("byteOffset", 0)
		return [struct.unpack_from("<%d%s" % (n, kinds[a["componentType"]]), raw, at + k * step) for k in range(a["count"])]

	groups, looks = {}, {}

	def turned(v, q):
		x, y, z, w = q
		t = [2 * (y * v[2] - z * v[1]), 2 * (z * v[0] - x * v[2]), 2 * (x * v[1] - y * v[0])]
		return [v[0] + w * t[0] + y * t[2] - z * t[1], v[1] + w * t[1] + z * t[0] - x * t[2], v[2] + w * t[2] + x * t[1] - y * t[0]]

	def walk(i, above):
		node = doc["nodes"][i]
		if "scale" in node or "matrix" in node:
			sys.exit("a part is scaled: " + str(node))
		chain = [(node.get("rotation", (0, 0, 0, 1)), node.get("translation", (0, 0, 0)))] + above

		def placed(v, moves):
			for turn, shift in chain:
				v = turned(v, turn)
				v = [a + b for a, b in zip(v, shift)] if moves else v
			return tuple(round(a, 5) for a in v)

		for p in doc["meshes"][node["mesh"]]["primitives"] if "mesh" in node else []:
			spots, sides = values(p["attributes"]["POSITION"]), values(p["attributes"]["NORMAL"])
			look = doc["materials"][p["material"]]
			looks[look["name"]] = {k: v for k, v in look.items() if k in ("pbrMetallicRoughness", "emissiveFactor")}
			groups.setdefault(look["name"], []).extend((placed(spots[k], True), placed(sides[k], False)) for (k,) in values(p["indices"]))
		for child in node.get("children", []):
			walk(child, chain)

	for i in doc["scenes"][0]["nodes"]:
		walk(i, [])
	return groups, looks


for source in sorted(here.glob("*.marmor")):
	helpers, files = [], {}
	for line in source.read_text("utf-8").splitlines():
		if line.startswith("def "):
			helpers.append(line)
		elif " = " in line and not line.startswith("#"):
			files.setdefault(line.split("__")[0], []).extend(spread(line))
	for name, parts in files.items():
		with tempfile.TemporaryDirectory() as folder:
			script = pathlib.Path(folder) / "one.marmor"
			script.write_text("\n".join(helpers + [f"{n} = {b}" for n, b in parts]) + "\n", "utf-8")
			went = subprocess.run(sys.argv[1:] + ["eval", "--strict", "--scene", "--out", folder + "/one.glb", "--render", f"/tmp/made_{name}.png", "--view", "iso", "--size", "400", str(script)], capture_output=True, text=True)
			if went.returncode:
				sys.exit(f"{name}: {went.stdout}{went.stderr}")
			pack.solid(name, *read(folder + "/one.glb"), made / (name + ".glb"))
