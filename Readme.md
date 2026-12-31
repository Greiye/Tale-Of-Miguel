# The Tale of Miguel: Audio Engineer

A game that teaches audio engineering for Dolby Atmos through action encounters: something is on its way, slowed down, and what you hear or work
out decides how it ends. The story is set in the present day. Everything is made of plain shapes until there is art for it.

The engine (slowed clock, health, running back, solution page, reviews, handbook) comes from Artheria : Academy, which is built on
[COGITO 1.2.0](https://codeberg.org/Phazorknight/Cogito). Use **Godot 4.8**. Dolby and Dolby Atmos are trademarks of Dolby Laboratories, which has nothing to do with this game.

## Play

Open the project in Godot and press F5, or double-click `Play Tale of Miguel.cmd` with `Godot-4.8-web-tools` next to this folder. Put on headphones for module 1.

**Miguel's story** on the course page plays all four encounters inside chapter 1. Each can also be played by itself:

| Encounter | What it practises |
|---|---|
| The unseen sound | Front, back, left and right by ear, over headphones |
| The sound overhead | The same with sounds from above |
| The late wave | The delay, in ms or samples, that lines up two speakers at different distances |
| The loudness gate | The smallest cut that meets the loudness and the true peak limit |

- A near miss costs 10 to 20 of 100 health, a wide one 40. Afterwards you can see how it goes, and run it back with the same numbers.
- The clock is 5 minutes: 1 to 15, or off.
- Only a first answer without help counts for the reviews. What was missed comes back sooner (`user://reviews.cfg`).

The limits are the ones Apple Music sets for Dolby Atmos (at most -18 LKFS and -1 dBTP). The speed of sound is 343 m/s, the sample rate 48 kHz.
The clips use the ears of one measured dummy head (SADIE). Front and back can sound alike to you when your own ears differ from it.

## Where things are

- `game/atmos/`: `atmos_maker.gd` makes the problems and grades the answers, `atmos_state.gd` has the rules. Neither knows about cameras or buttons.
  `*_stage.gd` show them, `atmos_scene.gd` runs them, `book/` is the handbook, `sound/` the clips.
- `game/story/`: `chapter_1.dialogue` is every word of the story (Dialogue Manager's format), `story_state.gd` the order of the parts and what was chosen,
  `story_stage.gd` the sets and people, `story_box.gd` the speech box, `story.gd` plays it. The place is kept in `user://miguel_story.cfg`.
- `game/courses/atmos.tres`: what the menu shows, and the topics that come back.
- `game/core/`: what every encounter shares. `figure.gd` is the stand-in for the player, `encounter_stage.gd` has the floor and the air.
- `game/gothic/`: colours, fonts and frames of the menu and the book.
- `tools/sound/make_bearing_clips.py`: makes the clips anew. They have to stay uncompressed (`compress/mode=0`), or the cues for front and back suffer.

To add an encounter or a course, see [docs/adding-a-course.md](docs/adding-a-course.md).

## Tests

    powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1
    godot --headless --path . res://game/tests/atmos_test.tscn
    godot --path . --resolution 1600x900 res://game/tests/atmos_pictures.tscn -- <folder> [bearing | height | delay | limits]

`atmos_test` works 1,500 problems of each kind out again another way, measures the clips, and plays every encounter. `-- --lines` prints samples.
`story_test` goes through every line and answer of the story, and plays it with saving, leaving and skipping. `story_pictures` takes a picture of each set.

## In a browser

https://greiye.github.io/Tale-Of-Miguel/ is built and published by `.github/workflows/pages.yml` after every push to `main`. The repository needs
Settings > Pages > Source: GitHub Actions, once. `tools/web/build_web.sh` makes the same build on Linux without a window, `build_web.cmd` on Windows.
Progress is kept in the browser. On a phone, hold it sideways.

Credits and licences are in `THIRD_PARTY.md`.
