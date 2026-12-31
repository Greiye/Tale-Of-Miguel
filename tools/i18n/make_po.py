"""Makes the Spanish catalogues in game/i18n: es_story.po from chapter_1.es.txt, line by line beside the English chapter, and
es.po and es_blanks.json from es.json. Run it after a change to either: python3 -I tools/i18n/make_po.py"""
import json, pathlib, re, sys

here = pathlib.Path(__file__).resolve().parent
game = here.parents[1] / "game"
HEAD = 'msgid ""\nmsgstr ""\n"Language: es\\n"\n"Content-Type: text/plain; charset=UTF-8\\n"\n"Content-Transfer-Encoding: 8bit\\n"\n'


def quoted(text):
	return json.dumps(text, ensure_ascii=False)


def parts(line):
	"""Who speaks ("-" for an answer, "" for the narrator), and what."""
	if line.startswith("- "):
		return "-", line[2:]
	found = re.match(r"([A-ZÁÉÍÓÚ][\wáéíóúñ]+): (.*)", line)
	return found.groups() if found else ("", line)


english = [line.strip() for line in (game / "story/chapter_1.dialogue").read_text("utf-8").splitlines()]
english = [line for line in english if line and not re.match(r"(~ |=>|do |if |elif |else$)", line)]
spanish = [line.strip() for line in (here / "chapter_1.es.txt").read_text("utf-8").splitlines() if line.strip()]
made = {}
for number, (one, other) in enumerate(zip(english, spanish), 1):
	(who, words), (whom, said) = parts(one), parts(other)
	if who != whom:
		sys.exit(f"Line {number} is spoken by somebody else:\n{one}\n{other}")
	if made.setdefault(words, said) != said:
		sys.exit(f"Line {number} was translated in another way before:\n{one}\n{other}")
if len(english) != len(spanish):
	sys.exit(f"{len(english)} lines in English, {len(spanish)} in Spanish")
(game / "i18n/es_story.po").write_text(HEAD + "".join(f'\nmsgctxt "dialogue"\nmsgid {quoted(a)}\nmsgstr {quoted(b)}\n' for a, b in made.items()), "utf-8")

pairs = json.loads((here / "es.json").read_text("utf-8"))
blanks = {}
for a, b in list(pairs.items()):
	if sorted(re.findall(r"{\w+}", a)) != sorted(re.findall(r"{\w+}", b)):
		sys.exit(f"The blanks differ:\n{a}\n{b}")
	if "{" in a or a == "1 samples": # which "{n} samples" would take
		blanks[a] = pairs.pop(a)
(game / "i18n/es.po").write_text(HEAD + "".join(f"\nmsgid {quoted(a)}\nmsgstr {quoted(b)}\n" for a, b in pairs.items()), "utf-8")
(game / "i18n/es_blanks.json").write_text(json.dumps(blanks, ensure_ascii=False, indent="\t") + "\n", "utf-8")
print(len(made), "lines of the story,", len(pairs), "other texts,", len(blanks), "with blanks")
