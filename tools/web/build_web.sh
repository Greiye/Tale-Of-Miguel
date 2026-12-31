#!/usr/bin/env bash
# Builds the browser version without a window, on Linux: build/web, ready for GitHub Pages or any other web server.
# The same steps as build_web.ps1. Needs Godot 4.8 (GODOT, or "godot" on the path) and its web_nothreads_release.zip template.
set -euo pipefail
project="$(cd "$(dirname "$0")/../.." && pwd)"
godot="${GODOT:-godot}"
build="$project/build"
work="$build/work"
web="$build/web"
mkdir -p "$work"
touch "$build/.gdignore"

# A copy, because the export needs a preset and leaves out the tests. Its .godot folder is kept, so later builds are quicker.
find "$work" -mindepth 1 -maxdepth 1 ! -name .godot -exec rm -rf {} +
(cd "$project" && tar -cf - --exclude=./.git --exclude=./.github --exclude=./.godot --exclude=./build --exclude=./docs --exclude=./tools --exclude=./game/tests .) | tar -xf - -C "$work"
cp "$project/tools/web/export_presets.cfg" "$work/"

run() { # what, folder, "roughly" or "strictly", Godot's arguments
	local what="$1" folder="$2" how="$3" code=0
	shift 3
	echo "$what..."
	"$godot" --headless --path "$folder" "$@" > "$build/log.txt" 2>&1 || code=$?
	[ "$how" = roughly ] && return 0
	if [ "$code" -ne 0 ] || grep -qE 'SCRIPT ERROR|Parse Error|Export failed|export template' "$build/log.txt"; then
		grep -E 'ERROR|Error|failed' "$build/log.txt" | head -20
		echo "$what went wrong (exit code $code). See $build/log.txt."
		exit 1
	fi
}

# The first time round, files refer to others that aren't imported yet. The second time nothing may be missing.
run Importing "$work" roughly --import
run "Checking the import" "$work" strictly --import
rm -rf "$web"
mkdir -p "$web"
run Exporting "$work" strictly --export-release Web "$web/index.html"
[ -f "$web/index.pck" ] || { echo "Godot made no game file."; exit 1; }
run "Opening everything in the package" "$web" strictly --main-pack "$web/index.pck" --script "$project/tools/web/check_package.gd"
grep -qE 'OPENED [0-9]{2,}' "$build/log.txt" || { echo "The package was not checked."; exit 1; }

cp "$project/THIRD_PARTY.md" "$project/LICENSE" "$project"/game/gothic/fonts/*_LICENSE.txt "$project/game/atmos/sound/SADIE_LICENSE.txt" "$web/"
touch "$web/.nojekyll" # GitHub Pages then leaves the files as they are
du -sh "$web"
