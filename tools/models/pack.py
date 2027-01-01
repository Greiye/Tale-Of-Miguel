"""Makes small .glb files from the packs as they were downloaded: pack.py <in.obj or in.gltf> <out.glb>
People keep only the clips named in CLIPS. Props from .obj get their .mtl colours, which Blender wrote as linear values."""
import base64, json, struct, sys, pathlib

CLIPS = {"Idle", "Idle_Neutral", "Death", "HitRecieve", "Interact", "Wave"}
SIZE = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4}
PARTS = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def write(doc, data, out):
	doc["buffers"] = [{"byteLength": len(data)}]
	text = json.dumps(doc, separators=(",", ":")).encode()
	text += b" " * (-len(text) % 4)
	data += b"\0" * (-len(data) % 4)
	pathlib.Path(out).write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(data)) + struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(data), b"BIN\0") + data)
	print(out, len(data) // 1024, "KB")


def gltf(path, out):
	doc = json.loads(pathlib.Path(path).read_text("utf-8"))
	raw = [base64.b64decode(b["uri"].split(",", 1)[1]) for b in doc["buffers"]]
	if "animations" in doc:
		doc["animations"] = [a for a in doc["animations"] if a["name"] in CLIPS]
	data, places, accessors = b"", [], []
	moved = {}

	def keep(old):
		if old in moved:
			return moved[old]
		a = dict(doc["accessors"][old])
		view = doc["bufferViews"][a["bufferView"]]
		wide = SIZE[a["componentType"]] * PARTS[a["type"]]
		step = view.get("byteStride", wide)
		at = view.get("byteOffset", 0) + a.get("byteOffset", 0)
		piece = raw[view["buffer"]]
		piece = b"".join(piece[at + i * step:at + i * step + wide] for i in range(a["count"]))
		nonlocal data
		data += b"\0" * (-len(data) % 4)
		places.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(piece)})
		data += piece
		a["bufferView"] = len(places) - 1
		a.pop("byteOffset", None)
		accessors.append(a)
		moved[old] = len(accessors) - 1
		return moved[old]

	for mesh in doc.get("meshes", []):
		for p in mesh["primitives"]:
			p["attributes"] = {k: keep(v) for k, v in p["attributes"].items() if not k.startswith(("TEXCOORD", "COLOR")) or "images" in doc}
			if "indices" in p:
				p["indices"] = keep(p["indices"])
	for skin in doc.get("skins", []):
		skin["inverseBindMatrices"] = keep(skin["inverseBindMatrices"])
	for a in doc.get("animations", []):
		for s in a["samplers"]:
			s["input"], s["output"] = keep(s["input"]), keep(s["output"])
	for picture in doc.get("images", []):
		if "uri" in picture:
			piece = base64.b64decode(picture.pop("uri").split(",", 1)[1])
		else:
			view = doc["bufferViews"][picture["bufferView"]]
			at = view.get("byteOffset", 0)
			piece = raw[view["buffer"]][at:at + view["byteLength"]]
		data += b"\0" * (-len(data) % 4)
		places.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(piece)})
		data += piece
		picture["bufferView"] = len(places) - 1
	doc["bufferViews"], doc["accessors"] = places, accessors
	write(doc, data, out)


def obj(path, out):
	path = pathlib.Path(path)
	colors, name = {}, ""
	for line in path.with_suffix(".mtl").read_text("utf-8", "replace").splitlines():
		w = line.split()
		if w[:1] == ["newmtl"]:
			name = w[1]
		elif w[:1] == ["Kd"]:
			colors[name] = [float(x) for x in w[1:4]]
	spots, sides, groups = [], [], {}
	for line in path.read_text("utf-8", "replace").splitlines():
		w = line.split()
		if not w:
			continue
		if w[0] == "v":
			spots.append(tuple(map(float, w[1:4])))
		elif w[0] == "vn":
			sides.append(tuple(map(float, w[1:4])))
		elif w[0] == "usemtl":
			name = w[1]
		elif w[0] == "f":
			corners = []
			for c in w[1:]:
				n = c.split("/")
				corners.append((spots[int(n[0]) - 1], sides[int(n[2]) - 1]))
			for i in range(1, len(corners) - 1):
				groups.setdefault(name, []).extend([corners[0], corners[i], corners[i + 1]])
	low = [min(s[k] for s in spots) for k in range(3)]
	high = [max(s[k] for s in spots) for k in range(3)]
	shift = ((low[0] + high[0]) / 2, low[1], (low[2] + high[2]) / 2)  # stands on the middle of its base
	looks = {n: {"pbrMetallicRoughness": {"baseColorFactor": [min(x, 1) for x in c] + [1], "metallicFactor": 0, "roughnessFactor": 0.8}} for n, c in colors.items()}
	groups = {n: [(tuple(c[0][k] - shift[k] for k in range(3)), c[1]) for c in corners] for n, corners in groups.items()}
	print("  ", path.stem, [round(high[k] - low[k], 2) for k in range(3)])
	solid(path.stem, groups, looks, out)


def solid(title, groups, looks, out):
	"""One mesh with a surface for each material. "groups": corners (place, normal) in threes, by material."""
	doc = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": title}], "meshes": [{"primitives": []}], "materials": [], "accessors": [], "bufferViews": []}
	data = b""

	def add(piece, kind, part, count, **more):
		nonlocal data
		data += b"\0" * (-len(data) % 4)
		doc["bufferViews"].append({"buffer": 0, "byteOffset": len(data), "byteLength": len(piece)})
		data += piece
		doc["accessors"].append({"bufferView": len(doc["bufferViews"]) - 1, "componentType": kind, "type": part, "count": count, **more})
		return len(doc["accessors"]) - 1

	for name, corners in groups.items():
		known, order = {}, []
		for c in corners:
			order.append(known.setdefault(c, len(known)))
		at = [c[0] for c in known]
		doc["materials"].append({**looks[name], "name": name})
		doc["meshes"][0]["primitives"].append({"material": len(doc["materials"]) - 1, "attributes": {
			"POSITION": add(b"".join(struct.pack("<3f", *p) for p in at), 5126, "VEC3", len(at), min=[min(p[k] for p in at) for k in range(3)], max=[max(p[k] for p in at) for k in range(3)]),
			"NORMAL": add(b"".join(struct.pack("<3f", *c[1]) for c in known), 5126, "VEC3", len(at))},
			"indices": add(b"".join(struct.pack("<I", i) for i in order), 5125, "SCALAR", len(order))})
	write(doc, data, out)


if __name__ == "__main__":
	(obj if sys.argv[1].endswith(".obj") else gltf)(sys.argv[1], sys.argv[2])
