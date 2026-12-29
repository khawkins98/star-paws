extends RefCounted

## Each set contrasts meanings. Include only real spellings. We hide irrelevant
## distractors such as "hair" when comparing the sound of "hear" and "here".
const PAIRS := [
	["hear", "here"],
	["their", "there", "they’re"],
	["see", "sea"],
	["pear", "pair", "pare"],
	["night", "knight"],
	["for", "four"],
	["too", "to", "two"],
	["weak", "week"],
	["write", "right", "rite"],
	["one", "won"],
	["new", "knew"],
	["through", "threw"],
	["hole", "whole"],
	["peace", "piece"]
]

# Caption below the drawing, followed by a short contrast for a second try.
const MEANING := {
	"hear": ["pick up a sound", "You hear with your ear."],
	"here": ["in this place", "Where are we? Right here!"],
	"their": ["owned by them", "The ship belongs to them. It’s their ship."],
	"there": ["in that place", "Here and there are both places."],
	"they’re": ["they are", "“They’re” is short for “they are”."],
	"see": ["look with your eyes", "The two e’s in see can be a pair of eyes."],
	"sea": ["salt water", "Sea and tea both end in ea. Both are wet!"],
	"pear": ["a fruit", "You can pick a pear from a tree."],
	"pair": ["two that go together", "Your two boots make a pair."],
	"pare": ["trim or peel", "You can pare the skin off an apple."],
	"night": ["when it’s dark", "The moon shines at night."],
	"knight": ["a person in armour", "A knight can wear a helmet."],
	"for": ["who gets it", "I have a present for you."],
	"four": ["a number", "Count the stars. There are four."],
	"too": ["as well", "I have a hat. You have one too!"],
	"to": ["heading towards", "We fly to the moon."],
	"two": ["a number", "Count the stars. There are two."],
	"weak": ["low on strength", "A weak battery hasn’t much power."],
	"week": ["seven days", "Seven days make a week."],
	"write": ["make words", "You can write with a pencil."],
	"right": ["opposite of left", "This arrow points right."],
	"rite": ["a ceremony", "Lighting a candle can be part of a rite."],
	"one": ["just a single thing", "Count the stars. There’s only one."],
	"won": ["came first", "Our team won the cup!"],
	"new": ["fresh", "This new panel is ready to use."],
	"knew": ["already understood", "Yesterday Pip knew the answer."],
	"through": ["in one side, out the other", "A beam passes through a gap."],
	"threw": ["tossed", "Pip threw the ball."],
	"hole": ["an opening", "Light can shine into a hole."],
	"whole": ["all of it", "A whole cake has no slices missing."],
	"peace": ["calm", "The baby sleeps in peace and quiet."],
	"piece": ["one part", "This piece is one slice of cake."]
}

# Common frame around the part that must be recalled. Use whole-word
# choices when a partial spelling would cue the answer or create a non-word.
const FRAME := {
	"hear": ["h", ""], "here": ["h", ""],
	"see": ["s", ""], "sea": ["s", ""],
	"pear": ["p", ""], "pair": ["p", ""], "pare": ["p", ""],
	"weak": ["w", "k"], "week": ["w", "k"],
	"peace": ["p", "ce"], "piece": ["p", "ce"],
	"through": ["thr", ""], "threw": ["thr", ""]
}

# Visual memory aids. An underline marks letters to notice, not phonemes.
const LOOK := {
	"hear": "ear",
	"here": "ere",
	"there": "here",
	"their": "ir",
	"they’re": "’",
	"see": "ee",
	"sea": "ea",
	"pear": "ear",
	"pair": "air",
	"pare": "are",
	"knight": "k",
	"four": "u",
	"too": "oo",
	"two": "w",
	"weak": "ea",
	"week": "ee",
	"write": "w",
	"right": "igh",
	"knew": "k",
	"through": "ough",
	"threw": "ew",
	"whole": "w",
	"peace": "ea",
	"piece": "ie"
}

# For the dial, the stations ask for a LABEL. Each also gets a line to read.
# Two gaps, an intact part and two analogies. The first analogy uses the
# start of a word except for soft, where we need the t at the end.
const LABELS := {
	"whisper":
	{
		"meaning": "speak with a breath",
		"line": "I can ___ to the caller.",
		"parts": ["wh", "isp", "er"],
		"models": ["which", "helper"],
		"other": ["sh", "ar"],
		"check": "Spot wh at the start and er at the end."
	},
	"quiet":
	{
		"meaning": "very little noise",
		"line": "Keep the tuba ___.",
		"parts": ["qui", "", "et"],
		"models": ["quick", "pocket"],
		"other": ["que", "te"],
		"check": "Say it in two beats. Quiet ends in et, like pocket."
	},
	"gentle":
	{
		"meaning": "soft and kind",
		"line": "Try a ___ hello.",
		"parts": ["g", "ent", "le"],
		"models": ["giant", "little"],
		"other": ["j", "el"],
		"check": "Here g sounds like j, as in giant. The ending is le."
	},
	"softly":
	{
		"meaning": "in a soft voice",
		"line": "Sing ___ to the caller.",
		"parts": ["t", "", "ly"],
		"models": ["soft", "slowly"],
		"other": ["d", "ley"],
		"check": "Keep the whole word soft. Add ly to tell how Pip sings."
	}
}


static func contrast(word: String) -> Array:
	for group: Array in PAIRS:
		if word in group:
			return group.duplicate()
	return []


# Take the line containing the gap, keeping contractions and final punctuation.
# Quotation marks, trailing commas and surrounding narration stay in the prompt.
static func line(text: String, word: String) -> String:
	if word in LABELS:
		return LABELS[word].line
	if word == "they’re":
		return "___ waiting for us."
	var sides := text.split("___")
	var start := maxi(sides[0].rfind("“"), sides[0].rfind("."))
	var left := sides[0].substr(start + 1).strip_edges(true, false)
	var right := sides[1].get_slice("”", 0).get_slice(".", 0).trim_suffix(",")
	if not right.ends_with("!") and not right.ends_with("?"):
		right += "."
	return left.left(1).to_upper() + left.substr(1) + "___" + right
