# Adding a course

A course is a set of new files. The menu, the reviews, the book and the test runner find them by themselves.

## 1. The course file

`game/courses/<id>.tres`. The menu shows every `.tres` file in that folder.

| Field | What it is |
| --- | --- |
| `id` | Its own short name, letters and underscores. Progress is kept under it, so never change it later. |
| `title`, `says`, `place` | The name, one line under it, and where it stands in the list (1 is Atmos). |
| `code`, `full_name` | The class it belongs to, such as `C955` and `Applied Probability and Statistics`. The menu then calls the course by them. Without a code it is called by both, as in "General: Reading electrical diagrams". Leave both out for a course that isn't a class: it goes by its `title`. |
| `parts` | What the class is made of, in order. The page has a heading for each part with something in it: `id`, `title` (in small letters), and if needed `module` (its number), `heading` (another heading than the title) and `outside = true` for what the class doesn't ask for. Can be left out. |
| `entries` | What can be played: `name` (of the button), `title`, and `opens` (a scene) or `does` (`book`). `main = true` marks the one that stands out. For the labels: `part`, `practises` (one line under the button), and `skill` (a few words). `kind` begins a scene that has several kinds with that one, and it takes its skill from the topic of that name. `id` is what `label()` finds the entry by. |
| `topics` | What comes back for review, in the order it's introduced: `id`, `title`, and `group` if it helps to sort them. `part` and `skill` as for the entries. |
| `book` | Leave it out for no book. `folder` with the chapters, `title`, `says`, and `front` for more lines on its first page. |
| `words` | Leave it out if the texts use no words of a story. Otherwise a `.json` file with both forms, see 6. |

```
[gd_resource type="Resource" script_class="Course" format=3]

[ext_resource type="Script" path="res://game/courses/course.gd" id="1"]

[resource]
script = ExtResource("1")
id = "example"
title = "Example"
says = "One line about it."
place = 3
entries = Array[Dictionary]([{
"name": "ExampleTrial",
"title": "The first encounter",
"opens": "res://game/example/example_trial.tscn",
"main": true
}, {
"name": "ExampleBook",
"title": "Read the book",
"does": "book"
}])
topics = Array[Dictionary]([{
"id": "reading",
"title": "Reading the first thing"
}])
book = {
"folder": "res://game/example/book",
"title": "Example book",
"says": "What it is about"
}
words = "res://game/example/words.json"
```

### Labels

`course.label("boxes")` gives "C955, one variable: box plots" for the topic or the entry with that id. A course without a code gives
"Reading wires: a wire", and "" when nothing is known. Let your panel return it from `_class_label()`, and call
`_add_class_label(column)` on the first page and on the result.

Label an encounter by what it really asks, not by its name. What the class doesn't ask for goes in a part with `outside = true`.
In a course with a `code`, every entry and every topic needs a part and a skill, and every entry a line. `atmos_test` checks that for this course.

A scene with several kinds asks `Course.take_asked()` when it opens: the kind that was picked on the course's page, or "" to show a
menu of its own. After a picked one it goes back to the main menu. See `game/atmos/atmos_trial.gd`.

## 2. Book pages

One `.json` file for each chapter in the book's folder, read in the order of their names (`01_first.json`):

```
{ "name": "first", "title": "The first thing", "page": [
	{ "text": "A paragraph." },
	{ "heading": "A small heading", "text": "More." },
	{ "example": "code", "prints": "what it answers" },
	{ "mistake": "code", "error": "what it says" },
	{ "shows": "res://game/example/drawing.gd" }
] }
```

`shows` puts a drawing on the page: a script that extends `Control` and sets its own `custom_minimum_size`.
`"turn": true` starts a block on the right page. Open the book with `Spellbook.of(Course.called("example"))`.

## 3. Reviews

```
var course := Course.called("example")
Reviews.right(course, "reading")    # right, without help
Reviews.practice(course, "reading") # right, but with help: nothing moves up
Reviews.miss(course, "reading")
```

Progress is kept in `user://reviews.cfg`, in a part of its own for each course, so two courses can both have a topic called
`reading`. A topic that isn't in the course file is ignored. The course's page in the menu says what is due today.

What counts is the course's decision. The Atmos rules are in `AtmosState`: nothing counts after running back, and an answer after comparing is practice.

### Help that fades

`FadingHelp` decides for every course which topics still get help step by step. It's kept with the reviews.

```
if FadingHelp.is_new(course, "reading"):
	pass # help along the way
var told := FadingHelp.take(course, { "reading": true }) # after an answer: { "faded": ["reading"], "back": [] }
```

- A topic is new until it was right once. From then on, help should wait until the whole answer is right, and right answers count.
- A miss brings the help back until the next right answer. `BACK_AFTER_MISS` in `fading_help.gd` switches that off for all courses.
- Count an answer as `practice` when help showed on the way, and as `right` otherwise. Your encounter knows which it was.
- Call `take()` only for answers that count: not after running back, and not when time ran out.

## 4. Encounters

Everything in `game/core` is shared and names no course (`core_test` checks that).

- `EncounterState`: the clock, health, pausing, slow motion, running back and saving. Set `phase = READY` in `_init()`.
- `ApproachScene` with an `ApproachStage`: something is on its way and one answer decides. Give it `_make_panel()`,
  `_make_stage()`, `_next_state()`, `_solution()` and `settle()`.
- `EncounterPanel`: the panel on the left and the pages. See `AtmosPanel`.
- `SpellOptions`: the settings for movement and the words, the same for all courses.

- `Purse`: the player's coin. `Purse.new(func(): return <the player's currency>)`, then `amount()`, `fill()` and `change()`,
  which never goes below nothing and says what really changed.
- `GameSaver`: saved games of a course with a world of its own. Keep a `game_id` from `GameSaver.new_id()` and a slot, and put
  both in what your node's `save()` returns. Then:

```
slot = GameSaver.slot_for(slot, game_id) # its own, or the first empty one
if not GameSaver.write(player, slot):
	pass # tell the player: GameSaver.NOT_SAVED
GameSaver.when_fine(slot, open_it) # opens it, or tells the player why not
```

  The save before the last one stays in `user://save_copies/<slot>`. A damaged one is never written over without a copy, and the
  player is offered the one before it. Load a save only after `look()` said `FINE`: a file that was cut off can hang Godot.
  The files themselves are COGITO's, and the names of folders and nodes in them are part of the format. Don't rename them.

The smallest whole example is the made-up encounter at the top of `game/tests/core_test.gd`.

## 5. Tests

A scene called `<something>_test.tscn` anywhere under `game` is found by itself. It has to end the game with exit code 0 when all
is well. To run them all:

```
powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1
```

## 6. Story words and real terms

The player chooses "Words: Real world" (how it starts) or "Words: Story", in the options of the main menu and on the pause page of
every encounter. Write the texts of the game in the words of the story. Give the other form in the file named under `words`:

```
[
	{ "story": "Type your spell here",
		"real": "Type your program here" },
	{ "story": "Line {n} broke the spell.",
		"real": "Line {n} stopped the program." }
]
```

- A pair is a whole text, or a whole sentence of one. Never a single word inside a sentence.
- `{n}` stands for whatever the game fills in, such as a number. Any name will do, and both forms need the same ones.
- Labels, buttons, signs in the scene and charts look themselves up. Text you draw yourself needs `CourseWords.say(text)`.
- Code must not change: call `CourseWords.keep(label)` on a label that shows code. What stands in “quotes” inside a text is left alone.
- Only the pairs of the open course are used, so two courses can say different things for the same sentence.
- A blank never reaches past the end of a sentence or a line.
- A title in `topics` can have a pair too, and is also changed inside a list, and in a blank called `{topics}`.

Nothing uses this yet: the Atmos course has no story words. The setting is back once a course names a `words` file.

## Shared files a new course may still have to touch

- `game/web/warm_up.gd`, only if the browser should prepare the course's own shaders ahead of time.
