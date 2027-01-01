# Languages

The game is in English and Spanish. It starts in the language of the computer or browser. The button on the main menu switches,
and so does the choice in the options.

- `tools/i18n/chapter_1.es.txt`: the story in Spanish, line by line in the order of `game/story/chapter_1.dialogue`.
- `tools/i18n/es.json`: everything else, by its English text. `{blanks}` stand for numbers and names.
- `python3 -I tools/i18n/make_po.py` makes `game/i18n/` from both. It stops when a line or a blank is missing. Don't edit `game/i18n/` by hand.
- `game/tests/spanish_test.tscn` fails when a text stays in English or sticks out of the window.

After a change to an English text, change its key in `es.json` too, or its line in `chapter_1.es.txt`.

The Spanish is Mexican Spanish with "tú".
