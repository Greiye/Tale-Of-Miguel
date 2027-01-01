"""Makes a detailed model small enough for the web, in the flat look of the others: shrink.py <in.glb> <out.glb> <share of points to keep> <texture size> <command of @gltf-transform/cli...>
Keeps only the colours: without a sky to reflect, metal would be black. With --weld at the end the normals go too, which lets it shrink further."""
import json, pathlib, struct, subprocess, sys, tempfile

source, target, share, size, *tool = sys.argv[1:]
weld = "--weld" in tool
tool = [one for one in tool if one != "--weld"]
data = pathlib.Path(source).read_bytes()
length = struct.unpack("<I", data[12:16])[0]
tree, rest = json.loads(data[20:20 + length]), data[20 + length:]
for one in tree["materials"]:
	look = one.setdefault("pbrMetallicRoughness", {})
	look.pop("metallicRoughnessTexture", None)
	look.update(metallicFactor=0.0, roughnessFactor=0.7)
	for extra in ["normalTexture", "occlusionTexture", "extensions"]:
		one.pop(extra, None)
for mesh in tree["meshes"]:
	for part in mesh["primitives"]:
		for extra in ["TANGENT", "TEXCOORD_1", "COLOR_0"] + ["NORMAL"] * weld:
			part["attributes"].pop(extra, None)
text = json.dumps(tree).encode()
text += b" " * (-len(text) % 4)
with tempfile.TemporaryDirectory() as folder:
	steps = [f"{folder}/{i}.glb" for i in range(3)]
	pathlib.Path(steps[0]).write_bytes(struct.pack("<4sII", b"glTF", 2, 20 + len(text) + len(rest)) + struct.pack("<II", len(text), 0x4E4F534A) + text + rest)
	for step in [
		["optimize", steps[0], steps[1], "--compress", "false", "--texture-compress", "false", "--simplify-ratio", share, "--simplify-error", "0.008", "--palette", "false", "--instance", "false"],
		["resize", steps[1], steps[2], "--width", size, "--height", size],
		["jpeg", steps[2], target, "--formats", "*", "--quality", "85"],
	]:
		subprocess.run(tool + step, check=True, stdout=subprocess.DEVNULL)
