"""Puts the parts of Quaternius' modular people that the game uses on one skeleton each: people.py <folder with men/ and women/>
In the result every mesh is a part with a name of its own, such as head_suit. Figure shows the ones that a person is made of."""
import base64, json, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import pack

out = pathlib.Path(__file__).resolve().parents[2] / "game/art/people"
PARTS = {
	"men": {"Casual_Hoodie": ["Body", "Head", "Feet"], "Casual_2": ["Body", "Head", "Legs"], "Worker": ["Body", "Head", "Legs", "Feet"], "Suit": ["Body", "Head", "Legs", "Feet"], "Adventurer": ["Head"]},
	"women": {"Casual": ["Body", "Head", "Legs", "Feet"], "Formal": ["Head", "Legs"], "Soldier": ["Head"], "Suit": ["Body", "Legs"], "Worker": ["Body", "Head"]},
}
CLIPS = {"Idle", "Death"}

for kind, files in PARTS.items():
	doc, data, places, accessors = None, b"", [], []
	for file, wanted in files.items():
		one = json.loads((pathlib.Path(sys.argv[1]) / kind / (file + ".gltf")).read_text("utf-8"))
		raw = [base64.b64decode(b["uri"].split(",", 1)[1]) for b in one["buffers"]]
		moved = {}

		def keep(old):
			global data
			if old not in moved:
				a = dict(one["accessors"][old])
				view = one["bufferViews"][a["bufferView"]]
				wide = pack.SIZE[a["componentType"]] * pack.PARTS[a["type"]]
				step, at = view.get("byteStride", wide), view.get("byteOffset", 0) + a.pop("byteOffset", 0)
				piece = b"".join(raw[view["buffer"]][at + i * step:at + i * step + wide] for i in range(a["count"]))
				data += b"\0" * (-len(data) % 4)
				places.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(piece)})
				data += piece
				a["bufferView"] = len(places) - 1
				accessors.append(a)
				moved[old] = len(accessors) - 1
			return moved[old]

		meshes = {n["name"]: n for n in one["nodes"] if "mesh" in n}
		if doc is None:
			doc = one
			names = {n["name"]: i for i, n in enumerate(one["nodes"])}
			armature = next(n for n in one["nodes"] if n["name"] == "CharacterArmature")
			armature["children"] = [c for c in armature["children"] if "mesh" not in one["nodes"][c]]
			old_meshes, old_skins, old_looks = one["meshes"], one["skins"], one["materials"]
			doc["animations"] = [a for a in one["animations"] if a["name"] in CLIPS]
			for a in doc["animations"]:
				for s in a["samplers"]:
					s["input"], s["output"] = keep(s["input"]), keep(s["output"])
			doc["meshes"], doc["skins"], doc["materials"] = [], [], []
		else:
			old_meshes, old_skins, old_looks = one["meshes"], one["skins"], one["materials"]
		for name, node in meshes.items():
			part = name.split("_")[-1]
			if part not in wanted:
				continue
			skin = old_skins[node["skin"]]
			doc["skins"].append({"joints": [names[one["nodes"][j]["name"]] for j in skin["joints"]], "inverseBindMatrices": keep(skin["inverseBindMatrices"])})
			pieces = {}
			for p in old_meshes[node["mesh"]]["primitives"]:
				look = old_looks[p["material"]]
				known = [m["name"] for m in doc["materials"]]
				if look["name"] not in known:
					doc["materials"].append({k: v for k, v in look.items() if k != "extensions"})
					known.append(look["name"])
				# the helmet can be worn by anybody
				to = "helmet" if part == "Head" and file == "Worker" and look["name"] == "Worker_Yellow" else part.lower() + "_" + file.lower().replace("casual_", "")
				pieces.setdefault(to, []).append({"material": known.index(look["name"]), "indices": keep(p["indices"]), "attributes": {k: keep(v) for k, v in p["attributes"].items() if not k.startswith(("TEXCOORD", "COLOR"))}})
			for to, primitives in pieces.items():
				doc["meshes"].append({"name": to, "primitives": primitives})
				doc["nodes"].append({"name": to, "mesh": len(doc["meshes"]) - 1, "skin": len(doc["skins"]) - 1})
				armature["children"].append(len(doc["nodes"]) - 1)
	# nodes of the meshes that were there before stay as empty ones, so the numbers of the bones don't change
	for n in doc["nodes"][:len(names)]:
		n.pop("mesh", None)
		n.pop("skin", None)
	doc["bufferViews"], doc["accessors"] = places, accessors
	pack.write(doc, data, out / (kind + ".glb"))
	print([m["name"] for m in doc["meshes"]], [m["name"] for m in doc["materials"]])
