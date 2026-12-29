extends RefCounted

## Each set gives three different masses for a packed toy and one set of
## reference weights. No totals are drawn from the scales while sealed.
const SIZE := 12
const PACKINGS := 3
const TOYS := [
	["Pogo", "A rocket rabbit! A turn of the key makes Pogo spring over the moon."],
	["Biscuit", "This bear can smell cinnamon buns from three planets away."],
	["Clover", "A cloud fox with a secret job. Clover paints the tips of sunsets."],
	["Button", "An owl with clockwork wings. Button delivers the post at midnight."],
	["Soda", "A flying pufferfish! Soda blows bubbles full of silly noises."],
	["Ripple", "This little squid once tickled Nori so much that she sneezed."],
	["Clack", "A crab with the loudest claws in the sky. Clack leads the parade."],
	["Orbit", "A tiny turtle with a galaxy on its shell. Where will Orbit land?"],
	["Whirr", "A helicopter bot! Whirr makes a breeze to cool the buns."],
	["Blink", "A pocket telescope that winks back at the stars."],
	["Fizz", "A little rocket that blasts off on fizzy lemonade."],
	["Jingle", "This bell bot rings the moon like a gong to wake Nori up."]
]
const SOUNDS := [
	"spring",
	"place",
	"spark",
	"glide",
	"jump",
	"magnet",
	"rail",
	"portal",
	"whistle",
	"trade",
	"boost",
	"ready"
]
const PACKS := [
	# Mystery masses, known weights, positions marked in kg on mixed loads.
	[[2, 3, 4], [1, 2, 3], []],
	[[4, 5, 6], [3, 1, 2, 4], []],
	[[5, 7, 8], [2, 4, 3, 1], []],
	[[8, 9, 10], [4, 1, 6, 3, 2], []],
	[[100, 150, 200], [50, 150, 100], []],
	[[200, 300, 400], [100, 200, 50, 150], []],
	[[350, 400, 450], [250, 150, 100, 200], []],
	[[500, 550, 650], [100, 300, 50, 200, 250], []],
	[[1000, 1250, 1500], [500, 1000, 250, 500], [2]],
	[[1500, 1750, 2000], [750, 250, 1000, 500], [3]],
	[[1750, 2000, 2250], [1000, 250, 500, 750, 1000], [1, 5]],
	[[2500, 2750, 3000], [500, 2000, 750, 1000, 250], [2, 4]]
]


static func pack(code: int) -> Dictionary:
	var toy := code % SIZE
	var row: Array = PACKS[toy]
	var mass: int = row[0][floori(code / float(SIZE))]
	var mixed := toy >= 8
	return {
		"name": "Parcel %d" % (toy + 1),
		"weights": [mass] + row[1],
		"base": "L" + ".".repeat(row[1].size()),
		"target": mass,
		"tip":
		(
			"1 kg = 1,000 g. The right pan shows grams."
			if mixed
			else "Put weights on the right. The heavier pan sinks."
		),
		"event": TOYS[toy][1],
		"kilos": row[2],
	}
