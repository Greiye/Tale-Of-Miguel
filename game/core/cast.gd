class_name Cast
## What everybody in the game is made of. "parts" are meshes of game/art/people/<body>.glb; "colors" are for one material of one part.

const BLACK := Color("1d1a1a")
const JEANS := Color("3a4a63")
const DARK := Color("2b2e36")

const LOOKS := {
	"Miguel": { "body": "men", "parts": ["head_suit", "body_hoodie", "legs_2", "feet_hoodie"], "skin": Color("b98560"), "hair": BLACK,
		"colors": { "body_hoodie/Purple": Color("3f6fa3"), "feet_hoodie/Purple": Color("32353d"), "legs_2/LightBlue": Color("333a49") } },
	"Elena": { "body": "women", "parts": ["head_soldier", "body_casual", "legs_casual", "feet_casual"], "skin": Color("b07c5a"), "hair": Color("2a2322"),
		"colors": { "body_casual/White": Color("8d5a86"), "legs_casual/Orange": DARK } },
	"Rubén": { "body": "men", "parts": ["head_worker", "body_2", "legs_worker", "feet_worker"], "skin": Color("a8744f"), "hair": Color("6e6a66"),
		"colors": { "body_2/LightBrown": Color("6c7350"), "legs_worker/Brown": Color("4e4a42"), "legs_worker/Brown2": Color("403c36") } },
	"Lucía": { "body": "women", "parts": ["head_casual", "body_casual", "legs_casual", "feet_casual"], "skin": Color("bd8a66"), "hair": BLACK, "size": 0.84,
		"colors": { "body_casual/White": Color("d9a93c"), "legs_casual/Orange": JEANS } },
	"Beto": { "body": "men", "parts": ["head_adventurer", "body_2", "legs_worker", "feet_worker"], "skin": Color("a06c48"), "hair": BLACK,
		"colors": { "body_2/LightBrown": Color("cf6a2a"), "legs_worker/Brown": JEANS, "legs_worker/Brown2": JEANS } },
	"Beto at work": { "body": "men", "parts": ["head_adventurer", "body_worker", "legs_worker", "feet_worker"], "skin": Color("a06c48"), "hair": BLACK },
	"Beto in bed": { "body": "men", "parts": ["head_adventurer", "body_2", "legs_2"], "skin": Color("98694a"), "hair": BLACK,
		"colors": { "body_2/LightBrown": Color("9fc4cf"), "legs_2/LightBlue": Color("9fc4cf") } },
	"Carmen": { "body": "women", "parts": ["head_formal", "body_suit", "legs_suit", "feet_casual"], "skin": Color("b1805d"), "hair": Color("57504f"),
		"colors": { "body_suit/Black": Color("b8566a"), "legs_suit/Black": DARK } },
	"Okafor": { "body": "men", "parts": ["head_hoodie", "body_suit", "legs_suit", "feet_suit"], "skin": Color("5b3c2b"), "hair": Color("4a4747"),
		"colors": { "body_suit/Suit": Color("2f7f7a"), "body_suit/Tie": Color("d8d4c8"), "legs_suit/Suit": DARK } },
	# the rest of Beto's house
	"cousin 1": { "body": "men", "parts": ["head_2", "body_worker", "legs_2", "feet_worker"], "skin": Color("a97650"), "hair": BLACK },
	"cousin 2": { "body": "women", "parts": ["head_casual", "body_worker", "legs_suit", "feet_casual"], "skin": Color("b98560"), "hair": Color("3b2a22") },
	"cousin 3": { "body": "women", "parts": ["head_soldier", "body_casual", "legs_formal", "feet_casual"], "skin": Color("a97650"), "hair": BLACK,
		"colors": { "body_casual/White": Color("c9c2b2"), "legs_formal/LimeGreen": Color("7d4a55") } },
	"cousin 4": { "body": "women", "parts": ["head_casual", "body_casual", "legs_casual", "feet_casual"], "skin": Color("b98560"), "hair": BLACK, "size": 0.68,
		"colors": { "body_casual/White": Color("6fa08a"), "legs_casual/Orange": Color("5a4a6a") } },
	"cousin 5": { "body": "men", "parts": ["head_suit", "body_hoodie", "legs_worker", "feet_suit"], "skin": Color("a06c48"), "hair": Color("2c2624"),
		"colors": { "body_hoodie/Purple": Color("6b6f78") } },
}
