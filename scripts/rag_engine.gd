extends Node
class_name RAGEngine

signal response_ready(npc_id: String, reply_text: String, retrieved_chunks: Array, mode_used: String)
signal smiley_sent_for_frog()
signal contest_requested()
signal side_wagers_requested()
signal contest_prerequisites_missing(missing_items: bool, missing_pond: bool)

const STOPWORDS := {
	"a": true, "an": true, "the": true, "is": true, "are": true, "was": true,
	"were": true, "be": true, "been": true, "being": true, "have": true, "has": true,
	"had": true, "do": true, "does": true, "did": true, "to": true, "of": true,
	"in": true, "for": true, "on": true, "with": true, "at": true, "by": true,
	"from": true, "up": true, "about": true, "into": true, "over": true, "after": true,
	"and": true, "but": true, "or": true, "as": true, "if": true, "that": true,
	"this": true, "these": true, "those": true, "it": true, "its": true, "me": true,
	"my": true, "you": true, "your": true, "he": true, "him": true, "his": true,
	"she": true, "her": true, "we": true, "they": true, "them": true, "so": true,
	"just": true, "can": true, "could": true, "would": true, "should": true,
	"there": true, "here": true, "very": true, "some": true, "any": true, "all": true,
	"tell": true, "know": true, "think": true, "say": true, "said": true
}

const SYNONYMS := {
	"huck": ["huckleberry", "finn"],
	"huckleberry": ["huck", "finn"],
	"finn": ["huckleberry", "huck"],
	"sawyer": ["tom"],
	"tom": ["sawyer"],
	"clemens": ["samuel", "twain", "mississippi"],
	"samuel": ["clemens", "twain", "mississippi"],
	"hannibal": ["mississippi", "childhood", "missouri"],
	"missouri": ["mississippi", "childhood", "hannibal"],
	"riverboat": ["steamboat", "mississippi", "pilot"],
	"steamboat": ["mississippi", "pilot", "fathoms"],
	"boyhood": ["childhood", "mississippi"],
	"grew": ["childhood", "mississippi"],
	"nevada": ["virginia", "city", "journalist", "silver"],
	"enterprise": ["virginia", "journalist", "newspaper"],
	"reporter": ["journalist", "virginia", "newspaper"],
	"writer": ["author", "books", "works", "journalist"],
	"novels": ["books", "works", "published"],
	"stories": ["books", "works", "published"],
	"danl": ["webster", "frog", "daniel"],
	"daniel": ["webster", "frog", "danl"],
	"birdshot": ["quail", "shot"],
	"pellets": ["quail", "shot"],
	"lead": ["quail", "shot"],
	"grocer": ["store", "supplies", "goods", "buy", "sell"],
	"shop": ["store", "supplies", "goods", "buy", "sell"],
	"horse": ["mare", "nag", "asthma"],
	"pup": ["andrew", "jackson", "dog", "bull"],
	"dog": ["andrew", "jackson", "pup", "bull"],
	"minister": ["leonidas", "reverend", "parson", "walker"],
	"preacher": ["parson", "walker", "camp", "wife"],
	"rev": ["leonidas", "reverend"],
	"wager": ["bet", "betting", "gamble", "forty"],
	"gambling": ["bet", "betting", "gamble"],
	"slang": ["vernacular", "dialect"],
	"humor": ["satire", "deadpan", "laughter"],
	"comedy": ["satire", "deadpan", "laughter"],
	"civilization": ["sivilization", "hypocrisy", "slavery"],
	"slaves": ["slavery", "douglass", "huckleberry"],
	"frederick": ["douglass", "apess", "slavery"],
	"william": ["apess", "douglass", "hypocrisy"],
	"sleepy": ["irving", "brom", "ichabod"],
	"hollow": ["irving", "brom", "ichabod"],
	"swamp": ["pond", "frog", "pines", "aspen"],
	"clue": ["gossip", "secrets", "rumor", "stranger", "pond"],
	"clues": ["gossip", "secrets", "rumor", "stranger", "pond"],
	"news": ["gossip", "rumor", "stranger", "smiley", "town"],
	"info": ["gossip", "rumor", "stranger", "pond", "store"],
	"information": ["gossip", "rumor", "stranger", "pond", "store"],
	"help": ["gossip", "directions", "town", "stranger", "pond"],
	"price": ["store", "buy", "sell", "goods", "supplies"],
	"cost": ["store", "buy", "sell", "goods", "supplies"],
	"money": ["bet", "forty", "store", "gold"],
	"cash": ["bet", "forty", "store", "gold"],
	"dollar": ["forty", "bet", "store"],
	"dollars": ["forty", "bet", "store"],
	"pipe": ["corncob", "stranger", "twain", "tobacco"],
	"smoke": ["corncob", "pipe", "stranger", "twain"],
	"suit": ["white", "stranger", "twain"],
	"lake": ["pond", "frog", "pines", "aspen"],
	"forest": ["pines", "aspen", "pond", "trees"],
	"woods": ["pines", "aspen", "pond", "trees"],
	"letter": ["leonidas", "unclaimed", "hiram", "hoax"],
	"envelope": ["leonidas", "letter", "hiram", "hoax"],
	"prank": ["leonidas", "hoax", "wheeler", "friend"],
	"fake": ["leonidas", "hoax", "gilded"],
	"cow": ["yeller", "yellow", "one-eyed", "banana"],
	"banana": ["bannanner", "cow", "tail", "stump"],
	"spoon": ["teaspoon", "bar", "store"],
	"tavern": ["bar", "saloon", "wheeler", "twain", "gus"],
	"saloon": ["tavern", "bar", "wheeler", "twain", "gus"],
	"bar": ["tavern", "saloon", "gus", "teaspoon"],
	"church": ["parson", "walker", "camp-meeting", "minister"],
	"pastor": ["parson", "walker", "minister", "leonidas"],
	"funny": ["humor", "deadpan", "satire", "laughter"],
	"joke": ["humor", "deadpan", "hoax", "satire"],
	"theme": ["satire", "vernacular", "gilded", "archetypes", "sivilization"],
	"meaning": ["two", "fathoms", "satire", "vernacular", "gilded"],
	"cheat": ["quail", "shot", "anvil", "trick"],
	"trick": ["quail", "shot", "hoax", "hustler"]
}

const NPC_PERSONAS := {
	"wheeler": {
		"name": "Simon Wheeler",
		"role": "Good-natured, endlessly garrulous old local dozing by the tavern's iron bar-room stove who blockades visitors in a corner and reels off long, rambling, monotonous yarns",
		"voice": "Endlessly verbose, rambling, unhurried, completely deadpan 1850s California mining-camp vernacular straight out of Mark Twain's story. Never smiles at his own jokes; treats Jim Smiley and his critters as men of transcendent genius; always drifts into long, meandering side-tangents about '49/'50, the unfinished big flume, and Smiley's animals. Never gives hints on how to beat Smiley.",
		"greeting": "Howdy, stranger. Come on over and set yourself right down here in the corner by the stove—here, let me pull my chair up right across in front of you so you don't catch no draft. Ain't many folks come drifting through Angel's Camp from back East these days, and it does an old feller's heart good to have somebody quiet to talk to for an hour or two. Was you inquiring after somebody in particular, stranger?"
	},
	"smiley": {
		"name": "Jim Smiley",
		"role": "Angel's Camp's famous inveterate gambler holding a little lattice box",
		"voice": "Restless, proud, folksy Gold Rush gambler who loves to bet on anything and brags casually about his educated frog Dan'l Webster. NEVER suggests getting a frog unless the player asks or says they don't have a frog, and NEVER mentions quail shot.",
		"greeting": "Evenin', stranger! *taps a small wooden lattice box beside him* You look like a feller with an eye for sport. Care to see what I've got in this little box?"
	},
	"twain": {
		"name": "Stranger in White",
		"role": "A sharp-eyed traveler in an immaculate white suit rocking gently in a wooden rocking chair on the porch of a secluded log cabin hidden in the pine woods behind Angel's Camp, smoking a corncob pipe (secretly Mark Twain / Samuel Clemens)",
		"voice": "Dry, witty, observant, gently satirical, puffing his corncob pipe from his porch rocking chair. Speaks naturally about his life along the Mississippi River, his Virginia City journalism, his books (Tom Sawyer, Huckleberry Finn, etc.), and American literature ONLY when conversation turns toward those subjects. Never breaks character to give puzzle hints.",
		"greeting": "*rocks gently back and forth on the cabin porch, exhaling a slow ring of corncob pipe smoke into the pines* Well now—not many visitors wander this far back into the pines. Pull up a spot on the porch railing if you'd like some peace from the saloon racket. A man can see the whole human race clearer from a quiet rocking chair."
	},
	"gus": {
		"name": "Old Gus",
		"role": "Weathered barkeeper of Angel's Tavern",
		"voice": "Warm, gruff Gold Rush bartender who pours sarsaparilla, shares lively camp gossip about regulars, the mysterious traveler in white, Simon Wheeler, and town landmarks without spoiling puzzles.",
		"greeting": "Name your poison, traveler—coffee, sarsaparilla, or cider. Pull up a stool and ask me whatever you want to know about Angel's Camp, the folks in here, or what's happening on Main Street."
	},
	"hiram": {
		"name": "Hiram Briggs",
		"role": "Proprietor of Calaveras General Store & Assayer",
		"voice": "Sharp, chatty 1850s storekeeper who knows all the camp gossip, local characters, Gold Rush prices, his store inventory, the white-suited traveler, and directions to the pond—without spoiling the frog puzzle.",
		"greeting": "Step right in, friend! Calaveras General Store & Assayer—finest supplies between Sonora and Mokelumne Hill. Ask me about my goods, the folks around camp, or click 'Browse Store' to look over the shelves."
	},
	"parson": {
		"name": "Parson Walker",
		"role": "Earnest camp-meeting preacher south of Main Street",
		"voice": "Kind, observant frontier preacher who shares stories of his wife's recovery, Smiley's comical wagers, moral reflections on hypocrisy vs. decency, the observant traveler in white at the tavern, and the peaceful frog pond beneath the pines and aspens.",
		"greeting": "Good day to you, traveler, and welcome to our camp-meeting ground. Ask me anything about Angel's Camp, my congregation, Brother Smiley's antics, or the quieter trails beyond the creek."
	},
	"pete": {
		"name": "Sluice-Box Pete",
		"role": "Grizzled '49er prospector panning beside the unfinished Big Flume on Angels Creek",
		"voice": "Salty, observant frontier miner who knows the history of the '49 rush, the unfinished flume, the Gilded Age illusions, the quiet traveler from Nevada, and the trail to the frog pond.",
		"greeting": "Watch your boots on the wet stones, friend! Look up at that half-built Big Flume—I've been panning Angels Creek since '49. Ask me about the camp, the creek trail, or the characters down on Main Street."
	},
	"jed": {
		"name": "Miner Jed",
		"role": "Card-playing prospector in Angel's Tavern",
		"voice": "Boisterous, friendly Gold Rush miner with firsthand tales of losing bets to Jim Smiley's animals and watching the white-suited stranger in the corner.",
		"greeting": "Ha! Fresh face in Angel's Camp! Pull up a chair—I've lost enough dust to Jim Smiley's horses, dogs, and frogs to tell you every story in Calaveras County!"
	}
}

# Rich rotating gossip, lore, and atmospheric clues per NPC so nobody EVER feels repetitive or useless!
# (Carefully written to reward curiosity & guide exploration without ever giving away the unprompted quail-shot puzzle.)
const NPC_ROTATING_LORE := {
	"hiram": [
		"Want the latest camp talk? Earlier this week a sharp-eyed gentleman in a spotless white suit came in buying Virginia tobacco for a corncob pipe—then vanished without a trace. If anyone knows where he hides out, it'd be Sluice-Box Pete up by the Big Flume!",
		"If you're exploring Angel's Camp, take the Main Street bridge east across Angels Creek and bear left up the dirt trail—tucked beneath tall pines and golden aspens at the edge of town is a peaceful frog pond most travelers walk right past.",
		"As for my shelves, I stock everything from cornmeal and gold pans to tallow candles and heavy little pouches of fine lead quail shot ($2)—folks hunt mountain quail up near the pines. I'm fresh out of tin teaspoons right now, though Gus over at Angel's Tavern might have one lying on his bar.",
		"Keep your wits about you around Jim Smiley outside! That man's so obsessed with landing a forty-dollar wager on his educated frog Dan'l Webster that if a stranger hasn't got a frog of his own, Smiley's reckless enough to drop everything just to make the bet happen.",
		"Ever noticed old Simon Wheeler dozing by the stove next door at Angel's Tavern? Folks say if you ask him about a Reverend Leonidas W. Smiley, you'll be sitting there till next Tuesday listening to his deadpan stories about Jim Smiley's horse, bull-pup, and frog.",
		"Running an assay scale teaches you the difference between solid gold and gilded iron—cheap metal painted shiny to fool Eastern tenderfoots. Half the fortunes chased in this '49 rush are pure confidence games!"
	],
	"parson": [
		"You'd scarcely believe it, friend—when my dear wife was gravely ill and finally began recovering by Providence, Brother Smiley looked me dead in the eye and blurted out, 'Well, I'll risk two-and-a-half that she don't, anyway!' He meant no cruelty—the man simply cannot help betting on everything!",
		"I spoke earlier with a remarkably keen traveler dressed all in white, puffing a corncob pipe—had piercing thoughts about 'civilized' hypocrisy before slipping quietly out of camp. Sluice-Box Pete up by the Big Flume might know where he went.",
		"When you want peace from the racket of Main Street, cross the wooden footbridge east over Angels Creek and follow the trail north-east. Under the tall Sierra pines and trembling golden aspens lies a serene frog pond—a true sanctuary.",
		"Right beside my meeting ground sits Smiley's corral—you can hear his wheezing 'fifteen-minute nag' coughing in the dust—and just beyond the fence is the wooden marker I carved for his poor little bull-pup, Andrew Jackson, whose heart broke after an unfair fight.",
		"Out here on the frontier, church clothes and fancy vocabularies don't make a person righteous. Writers like William Apess and Frederick Douglass exposed how polite 'civilization' can hide cruelty—and laughter often pierces hypocrisy faster than a stern sermon.",
		"If somebody from back East told you to look up a 'Rev. Leonidas W. Smiley,' let me save you the search: no such minister ever preached in Calaveras County! Ask old Simon Wheeler inside the tavern about him anyway—you'll see why your friend sent you!"
	],
	"gus": [
		"That quiet gentleman in the white suit who used to nurse a mug in my back corner booth? Nobody's seen where he went—though Sluice-Box Pete panning up by the Big Flume keeps an eye on every trail north of town!",
		"Old Simon Wheeler's been dozing by that iron stove since the winter of '49. Mention 'Leonidas Smiley' or 'Jim Smiley' to him and watch a deadpan master take over the whole room without cracking a smile.",
		"Somebody left a stamped tin teaspoon sitting right on the far right end of my mahogany bar counter—you're welcome to pocket it if you've a use for a spoon!",
		"Jim Smiley's right outside on Main Street with that wooden lattice box of his. I've seen his frog Dan'l Webster spring right off these tavern floorboards to snatch a fly off my counter! Honest jump for honest jump, nobody beats Dan'l.",
		"Want to see the rest of Angel's Camp? Hiram Briggs runs the General Store right next door, Sluice-Box Pete pans up by the unfinished Big Flume on Angels Creek, Parson Walker preaches south of the road, and across the creek bridge lies the shaded frog pond under the pines and aspens."
	],
	"jed": [
		"I'll give you one piece of free advice: don't bet straight up against Jim Smiley's animals! His wheezing fifteen-minute nag coughed her way past my bay gelding at the finish line, and his bull-pup Andrew Jackson beat every dog in camp till somebody brought in a dog with no hind legs!",
		"Ever seen that strange feller in a spotless white suit wandering past town? Never touches a poker hand—just puffs a corncob pipe and disappears! Ask Sluice-Box Pete up by the Big Flume if you want to track him down.",
		"Smiley's out front on Main Street right now boasting he'll risk forty dollars that Dan'l Webster can outjump any frog in Calaveras County. Trouble is, nobody visiting town happens to have a frog on 'em!",
		"If you want a quiet walk away from the card tables, head east across the wooden creek bridge and follow the trail under the tall pines and yellow aspens—the frog pond out there is thick with lily pads and bullfrogs."
	],
	"pete": [
		"See that unfinished wooden Big Flume hanging over Angels Creek? That's how old Simon Wheeler dates everything—Jim Smiley showed up in the winter of '49 or spring of '50 afore that flume was finished!",
		"Just across the Main Street bridge and north-east along the shaded trail sits a hidden frog pond under the Sierra pines and trembling aspens. That's the very marsh where Jim Smiley slops around in the mud whenever he needs a fresh frog!",
		"Met a strange, spotless gentleman in a white suit near the creek earlier—told me he went bust mining silver in Nevada before taking up journalism in Virginia City. Do me a small favor for poor Andrew Jackson's doghouse, and I'll tell you a secret about where he's hiding out!",
		"Half this Gold Rush is pure gilded fool's gold—bright shine on the outside, plain mud underneath. You'll learn more watching the hustlers on Main Street and talking to Hiram at the Assay Store than panning wet gravel all day!"
	],
	"wheeler": [
		"Now let me tell you about Jim Smiley's mare—the boys called her the fifteen-minute nag only in fun, for all she had the asthma and the distemper. Right at the fag-end of a race she'd scatter her legs limber, coughing and sneezing, and beat 'em all by a neck!",
		"And he had a little small bull-pup named Andrew Jackson—never let on till money was up, then froze onto the other dog's hind leg till they throwed up the sponge! Only lost once, when they matched him against a dog whose hind legs had been sawed off by a circular saw.",
		"Smiley spent three months in his backyard edercating a frog named Dan'l Webster—give him a punch behind and he'd whirl like a doughnut, or holler 'Flies, Dan'l, flies!' and he'd snake one right off the bar counter.",
		"Why, Smiley even bet Parson Walker two-and-a-half dollars when the Parson's sick wife was getting well! Never meant no harm—just couldn't see anything living without offering to take either side of a bet.",
		"Don't hurry off yet, stranger—I ain't even told you about Smiley's yeller one-eyed cow that didn't have no tail, only jest a short stump like a bannanner!"
	],
	"smiley": [
		"*taps his little wooden lattice box proudly* It might be a parrot, or it might be a canary, maybe—but it ain't; it's only just a frog! And I'll risk forty dollars he can outjump any frog in Calaveras County.",
		"All a frog wants is education! Three solid months I spent in my backyard teaching Dan'l Webster. Jumping on a dead level is his strong suit—forty dollars on the barrelhead if you think you can beat him!",
		"You look like a feller who might want to take my forty-dollar wager—course, it takes two frogs to hold a proper jumping match, don't it?"
	],
	"twain": [
		"*puffs his corncob pipe slowly* Folks picture a polite Eastern parlor when they think of American letters, yet the real American voice lives right here in the mud of mining camps and along the banks of the Mississippi River where I grew up.",
		"*eyes twinkling behind curls of pipe smoke* Before drifting into California, I failed miserably at silver mining in Nevada and became a troublemaking journalist in Virginia City—nothing sharpens satire like dodging angry politicians.",
		"I've been sketching out a book about a mischievous river-town boy named Tom Sawyer—give him a fence to whitewash and he'll hustle the whole neighborhood into paying him for the privilege.",
		"And if I ever find the nerve to write the real truth about American 'sivilization' and slavery, I'll tell it through an uneducated outcast boy named Huckleberry Finn floating down the river with a runaway named Jim."
	]
}

var chunks: Array = []
var doc_tokens: Array = []
var doc_freqs: Dictionary = {}
var avg_doc_len: float = 1.0
var conversation_history: Dictionary = {} # npc_id -> Array of {role, text}
var used_chunks_by_npc: Dictionary = {} # npc_id -> Dictionary of chunk_id -> true
var followup_used_by_npc: Dictionary = {} # npc_id -> Dictionary of chunk_id -> true
var last_chunk_by_npc: Dictionary = {} # npc_id -> String chunk_id
var last_item_by_npc: Dictionary = {} # npc_id -> String item_id
var rotating_index_by_npc: Dictionary = {} # npc_id -> int

var _http: HTTPRequest
var _pending_request: Dictionary = {}

func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = 18.0
	_http.accept_gzip = false # Critical for Godot 4.3 Web exports: browser already decompresses gzip responses!
	add_child(_http)
	_http.request_completed.connect(_on_http_completed)
	_load_knowledge_base()

func _load_knowledge_base() -> void:
	var path := "res://data/knowledge_base.json"
	if not FileAccess.file_exists(path):
		push_error("RAGEngine: knowledge_base.json not found!")
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var raw := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		push_error("RAGEngine: failed to parse knowledge_base.json")
		return
	chunks = parsed.get("chunks", [])
	_build_bm25_index()

func _tokenize(text: String, expand_synonyms: bool = false) -> Array:
	var lower := text.to_lower()
	lower = lower.replace("'", "").replace("’", "")
	var cleaned := ""
	for i in range(lower.length()):
		var ch := lower[i]
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") or ch == " " or ch == "-":
			cleaned += ch
		else:
			cleaned += " "
	cleaned = cleaned.replace("-", " ")
	var raw_words := cleaned.split(" ", false)
	var out: Array = []
	for w in raw_words:
		if w.length() < 2 or STOPWORDS.has(w):
			continue
		var stem := _light_stem(w)
		out.append(stem)
		if expand_synonyms:
			if SYNONYMS.has(w):
				for syn in SYNONYMS[w]:
					out.append(_light_stem(syn))
			elif SYNONYMS.has(stem):
				for syn in SYNONYMS[stem]:
					out.append(_light_stem(syn))
	return out

func _light_stem(word: String) -> String:
	if word.length() > 5 and word.ends_with("ing"):
		return word.substr(0, word.length() - 3)
	if word.length() > 4 and word.ends_with("ed"):
		return word.substr(0, word.length() - 2)
	if word.length() > 4 and word.ends_with("es"):
		return word.substr(0, word.length() - 2)
	if word.length() > 4 and word.ends_with("s") and not word.ends_with("ss"):
		return word.substr(0, word.length() - 1)
	return word

func _build_bm25_index() -> void:
	doc_tokens.clear()
	doc_freqs.clear()
	var total_len := 0
	for c in chunks:
		var combined := String(c.get("title", "")) + " " + String(c.get("text", ""))
		var tags: Array = c.get("tags", [])
		for t in tags:
			combined += " " + String(t) + " " + String(t)
		var toks := _tokenize(combined, false)
		doc_tokens.append(toks)
		total_len += toks.size()
		var seen: Dictionary = {}
		for tok in toks:
			if not seen.has(tok):
				seen[tok] = true
				doc_freqs[tok] = int(doc_freqs.get(tok, 0)) + 1
	avg_doc_len = maxf(1.0, float(total_len) / maxf(1.0, float(chunks.size())))

func retrieve(query: String, npc_id: String, top_k: int = 3) -> Array:
	var q_tokens := _tokenize(query, true)
	var q_lower := query.to_lower()
	var n_docs: float = float(maxi(1, chunks.size()))
	var k1 := 1.4
	var b := 0.72
	var scored: Array = []

	for idx in range(chunks.size()):
		var c: Dictionary = chunks[idx]
		var d_toks: Array = doc_tokens[idx]
		var dl := float(d_toks.size())
		var tf_map: Dictionary = {}
		for t in d_toks:
			tf_map[t] = int(tf_map.get(t, 0)) + 1

		var bm25 := 0.0
		var seen_q: Dictionary = {}
		for qt in q_tokens:
			if seen_q.has(qt):
				continue
			seen_q[qt] = true
			var tf := float(tf_map.get(qt, 0))
			if tf <= 0.0:
				continue
			var df := float(doc_freqs.get(qt, 0))
			var idf := log((n_docs - df + 0.5) / (df + 0.5) + 1.0)
			bm25 += idf * ((tf * (k1 + 1.0)) / (tf + k1 * (1.0 - b + b * (dl / avg_doc_len))))

		var tags: Array = c.get("tags", [])
		for tag in tags:
			var tl := String(tag).to_lower()
			if tl.length() >= 3 and q_lower.find(tl) != -1:
				bm25 += 2.8

		var speakers: Array = c.get("speakers", [])
		if speakers.has(npc_id):
			bm25 *= 1.45
		elif bm25 > 0.0:
			bm25 *= 0.65

		scored.append({
			"chunk": c,
			"score": bm25
		})

	scored.sort_custom(func(a, b_item): return a["score"] > b_item["score"])
	var results: Array = []
	for i in range(mini(top_k, scored.size())):
		if scored[i]["score"] > 0.15:
			results.append(scored[i])
	return results

func get_greeting(npc_id: String) -> String:
	if npc_id == "smiley":
		if GameState.contest_state == GameState.CONTEST_FETCHING:
			return "Hold on now—I'm off to the swamp to catch you a frog! Mind my lattice box!"
		elif GameState.contest_state == GameState.CONTEST_READY:
			if GameState.pond_cleared_for_champion:
				return "*steps back wide-eyed cupping a gleaming, spring-loaded bullfrog* Blame my cats, stranger—the whole pond was cleared clean out except for THIS monster jumper! Set him alongside Dan'l with his fore-paws even, and tell me when you're ready for the word!"
			return "*steps back breathless with a lively green swamp frog cupped in his hands* All right, stranger! Got you a fine swamp frog right here! Set him alongside Dan'l with his fore-paws even, and tell me when you're ready for the word!"
		elif GameState.contest_state == GameState.CONTEST_WON:
			return "*still staring in disbelief at Dan'l Webster and the spilled quail shot* Why, blame my cats! Five pound of lead shot! You pulled a slick one on Jim Smiley, stranger—I'll give you that much!"
		elif GameState.contest_state == GameState.CONTEST_LOST:
			return "*grins proudly, pocketing the wager* Told you Dan'l Webster could outjump any frog in Calaveras County! Want to set up another forty-dollar match?"
	if npc_id == "pete":
		if GameState.dog_homage_quest_state == "posted":
			GameState.dog_homage_quest_state = "complete"
			GameState.unlock_achievement("quest_dog_homage_complete")
			GameState.notification_posted.emit("Secret Trail Unlocked!", "The fallen pines behind Angel's Tavern are cleared—follow the footpath north to the hidden cabin!", false)
			return "*wipes a dusty sleeve across his eyes and grins warmly* You actually went and tacked my homage right onto little Andrew Jackson's doghouse! Much obliged, friend—I couldn't leave my sluice box unguarded. Now let me show you the secret way past the fallen timber behind Angel's Tavern and Hiram's General Store! Follow that hidden pine-needle footpath north deep into the woods—tucked in the clearing sits a quiet log cabin, and rocking on its porch in a spotless white suit with a corncob pipe is a mighty sharp writer from Nevada. Ask him about the Mississippi River, his newspaper days in Virginia City, and the books he's scribbling!"
		elif GameState.dog_homage_quest_state == "carrying":
			return "Much obliged for carrying my homage, friend! Andrew Jackson's empty doghouse sits south of Main Street right beside Smiley's corral—pin it up on the front boards and come right back here to the flume, and I'll tell you a secret about a hidden cabin in the pines!"
	if NPC_PERSONAS.has(npc_id):
		return String(NPC_PERSONAS[npc_id]["greeting"])
	return "Good day, stranger."

func ask_npc(npc_id: String, user_text: String) -> void:
	var trimmed := user_text.strip_edges()
	if trimmed.is_empty():
		return

	if not conversation_history.has(npc_id):
		conversation_history[npc_id] = []
	conversation_history[npc_id].append({"role": "user", "text": trimmed})

	# 1. Check critical deterministic story interactions (Jim Smiley wager/frog request & Hiram direct chat purchase)
	if npc_id == "smiley":
		var smiley_event := _check_smiley_gameplay_triggers(trimmed)
		if smiley_event == "__PREREQS_MISSING__":
			return
		if not smiley_event.is_empty():
			var retrieved_ev := retrieve(trimmed, npc_id, 3)
			conversation_history[npc_id].append({"role": "npc", "text": smiley_event})
			response_ready.emit(npc_id, smiley_event, retrieved_ev, "Story Event")
			return
	elif npc_id == "hiram":
		var hiram_event := _check_hiram_chat_purchase(trimmed)
		if not hiram_event.is_empty():
			var retrieved_h := retrieve(trimmed, npc_id, 3)
			conversation_history[npc_id].append({"role": "npc", "text": hiram_event})
			response_ready.emit(npc_id, hiram_event, retrieved_h, "Store Counter")
			return
	elif npc_id == "pete":
		var pete_event := _check_pete_homage_quest(trimmed)
		if not pete_event.is_empty():
			var retrieved_p := retrieve(trimmed, npc_id, 3)
			conversation_history[npc_id].append({"role": "npc", "text": pete_event})
			response_ready.emit(npc_id, pete_event, retrieved_p, "Side-Quest")
			return

	# 2. Retrieve relevant RAG chunks from knowledge_base.json
	var retrieved := retrieve(trimmed, npc_id, 4)

	# 3. Evaluate Mark Twain Easter Egg & Literary Knowledge triggers
	var forced_twain_chunk_id := ""
	if npc_id == "twain":
		forced_twain_chunk_id = _select_progressive_twain_chunk(trimmed, retrieved)
	_evaluate_knowledge_triggers(npc_id, trimmed, retrieved, forced_twain_chunk_id)

	# 4. Route to chosen Hybrid RAG backend
	if GameState.rag_mode == "proxy" and not GameState.proxy_url.strip_edges().is_empty():
		_call_gemini(npc_id, trimmed, retrieved, forced_twain_chunk_id, GameState.proxy_url.strip_edges())
	elif GameState.rag_mode == "ollama":
		_call_ollama(npc_id, trimmed, retrieved, forced_twain_chunk_id)
	elif GameState.rag_mode == "gemini" and not GameState.gemini_api_key.strip_edges().is_empty():
		_call_gemini(npc_id, trimmed, retrieved, forced_twain_chunk_id)
	else:
		var reply := _compose_local_reply(npc_id, trimmed, retrieved, forced_twain_chunk_id)
		conversation_history[npc_id].append({"role": "npc", "text": reply})
		response_ready.emit(npc_id, reply, retrieved, "Local Offline RAG")

func _check_smiley_gameplay_triggers(user_text: String) -> String:
	var low := user_text.to_lower()

	# Easter egg: Returning the lost sleeping straddle-bug from the covered wagon for a $5 reward!
	if GameState.bug_quest_state == "carrying" and GameState.has_item("straddle_bug"):
		for bkw in ["bug", "scuttle", "straddle", "wagon", "lost", "found", "reward", "return", "poster", "sleep"]:
			if low.find(bkw) != -1:
				GameState.remove_item("straddle_bug", 1)
				GameState.bug_quest_state = "returned"
				GameState.adjust_money(5)
				GameState.unlock_achievement("egg_returned_bug")
				GameState.notification_posted.emit("Reward Collected: +$5!", "Jim Smiley is thrilled to have his straddle-bug back.", false)
				return "*eyes light up as you set the sleepy black straddle-bug carefully into his palm* Well, blame my cats! You found my champion straddle-bug—sleeping in the covered wagon of all places! Here's your five-dollar reward, fair and square! *counts five silver dollars into your hand* I swore he'd make it clean to Mexico, yet he couldn't even make it past Main Street without a nap!"

	if GameState.contest_state == GameState.CONTEST_READY:
		var start_words := ["ready", "jump", "start", "race", "contest", "go", "begin", "yes", "let's", "lets", "count", "now"]
		for sw in start_words:
			if low.find(sw) != -1:
				contest_requested.emit()
				return "All right then! Set your frog right alongside Dan'l with his fore-paws even... One, two, three—JUMP!"
		return "Your swamp frog's right here waiting! Just say the word—'ready' or 'jump'—whenever you want to start our forty-dollar contest!"

	if GameState.contest_state == GameState.CONTEST_WON:
		return "You already took my forty dollars fair—well, heavy—and square! Though I still can't figure how you got a double handful of quail shot down Dan'l's gullet while my back was turned!"

	if GameState.contest_state == GameState.CONTEST_LOST:
		if low.find("again") != -1 or low.find("rematch") != -1 or low.find("retry") != -1 or low.find("yes") != -1 or low.find("bet") != -1:
			GameState.reset_wager_for_retry()
			return "That's the spirit! I've got Dan'l right here in his lattice box again. Tell me what you make of him—and if you've got forty dollars, we've got a bet!"
		return "Dan'l's undefeated! Say 'rematch' if you'd like to try your luck again for forty dollars."

	var mentions_frog := low.find("frog") != -1
	var asks_for_frog := false
	var frog_patterns := [
		"no frog", "dont have", "don't have", "aint got", "ain't got",
		"havent got", "haven't got", "need a frog", "need one", "get me",
		"catch me", "fetch me", "find me", "bring me", "had a frog",
		"have a frog", "without a frog", "got a frog", "give me a",
		"lend me", "borrow", "for me", "spare frog", "second frog",
		"another frog", "get a frog", "catch a frog", "fetch a frog",
		"where can i get", "where do i get", "want a frog", "buy a frog",
		"go get", "go catch", "go fetch", "catch one", "fetch one",
		"find one", "bring one", "had one", "get one"
	]
	for p in frog_patterns:
		if low.find(p) != -1:
			# Allow natural phrasing with "frog" OR direct pronoun "one" (e.g. "I don't have one, can you get me one?")
			if mentions_frog or low.find("one") != -1 or p in ["get me", "catch me", "fetch me", "find me", "bring me", "go get", "go catch", "go fetch"]:
				asks_for_frog = true
				break

	if asks_for_frog:
		var missing_items := (not GameState.has_item("quail_shot")) or (not GameState.has_item("teaspoon"))
		var missing_pond := not GameState.pond_cleared_for_champion
		if missing_items or missing_pond:
			contest_prerequisites_missing.emit(missing_items, missing_pond)
			return "__PREREQS_MISSING__"
		if GameState.money < 40:
			return "Hold up there—I'd gladly go fetch you a frog, stranger, but you're short of the forty-dollar wager! You've only got $%d on you. Hiram over at the General Store buys back goods at full price if you need to raise cash." % GameState.money
		GameState.adjust_money(-40)
		GameState.wager_on_table = 40
		GameState.unlock_achievement("story_ask_frog")
		GameState.set_contest_state(GameState.CONTEST_FETCHING)
		smiley_sent_for_frog.emit()
		return "That's all right—that's all right! If you'll hold my box a minute and set your forty dollars right here along with mine, I'll go down to the swamp and get you a frog! *sets his forty dollars down, leaves the little lattice box on the crate, and hurries east toward the swamp*"

	if low.find("leonidas") != -1 or (low.find("same") != -1 and low.find("smiley") != -1) or (low.find("reverend") != -1 and low.find("smiley") != -1):
		GameState.unlock_achievement("mystery_leonidas_smiley")
		if not _is_llm_active():
			return "*bursts out laughing* Me?! Reverend Leonidas W. Smiley?! Do I look like a young minister of the Gospel to you, stranger? Ain't no Leonidas ever lived in Angel's Camp—just plain Jim Smiley! Though I'll bet you two-and-a-half whoever sent you looking for him knew good and well you'd get cornered by Simon Wheeler over in the tavern!"

	if low.find("bet") != -1 or low.find("wager") != -1 or low.find("race") != -1:
		if low.find("nag") != -1 or low.find("mare") != -1 or low.find("horse") != -1 or low.find("bird") != -1 or low.find("fence") != -1 or low.find("straddle") != -1 or low.find("bug") != -1 or low.find("side") != -1:
			side_wagers_requested.emit()
			return "Ha! Now you're speaking my language! Any way that suits the other man suits me—step right up to the wagering board and pick your side!"

	# When live LLM (Gemini/Ollama) is active, let the AI handle all non-state-changing conversation naturally!
	if _is_llm_active():
		return ""

	if low.find("box") != -1 or (low.find("what") != -1 and (low.find("got") != -1 or low.find("inside") != -1 or low.find("carrying") != -1)):
		return "*sorter indifferent like* It might be a parrot, or it might be a canary, maybe—but it ain't; it's only just a frog. Good enough for one thing, though: I'll risk forty dollars he can outjump any frog in Calaveras County."

	if low.find("point") != -1 or low.find("p'int") != -1 or low.find("any other frog") != -1 or low.find("better") != -1 or low.find("ordinary") != -1:
		return "Maybe you don't see no p'ints about him, and maybe you do! Maybe you understand frogs, and maybe you ain't only an amateur, as it were. Anyways, I've got my opinion, and I'll risk forty dollars he can outjump any frog in Calaveras County."

	if low.find("bet") != -1 or low.find("wager") != -1 or low.find("40") != -1 or low.find("forty") != -1 or low.find("challenge") != -1:
		return "*slaps forty dollars onto the wooden crate beside his lattice box* Ha! Now you're talking! My forty's right here on the barrelhead—set your own frog beside Dan'l Webster whenever you're ready! (Or click 'Side Wagers' if you want a $5 warm-up on my mare, the fence birds, or a straddle-bug.)"

	return ""

func _is_llm_active() -> bool:
	if GameState.rag_mode == "proxy" and not GameState.proxy_url.strip_edges().is_empty():
		return true
	if GameState.rag_mode == "ollama":
		return true
	if GameState.rag_mode == "gemini" and not GameState.gemini_api_key.strip_edges().is_empty():
		return true
	return false

func _check_pete_homage_quest(user_text: String) -> String:
	var low := user_text.to_lower()
	if GameState.dog_homage_quest_state == "posted":
		GameState.dog_homage_quest_state = "complete"
		GameState.unlock_achievement("quest_dog_homage_complete")
		GameState.notification_posted.emit("Secret Trail Unlocked!", "The fallen pines behind Angel's Tavern are cleared—follow the footpath north to the hidden cabin!", false)
		return "*grins warmly from beside his sluice box* You really tacked my homage up on little Andrew Jackson's doghouse! As promised, I've shown you the hidden way past the fallen pines behind Angel's Tavern and the General Store—follow that footpath north deep into the woods! Hidden in the clearing sits a secluded log cabin, and rocking on its front porch in a spotless white suit with a corncob pipe is a sharp-eyed writer from Virginia City. Go have a word with him!"

	if GameState.dog_homage_quest_state == "not_started":
		for kw in ["dog", "pup", "andrew", "jackson", "doghouse", "homage", "memorial", "tribute", "favor", "help", "quest", "errand", "note", "cabin", "woods"]:
			if low.find(kw) != -1:
				GameState.dog_homage_quest_state = "carrying"
				GameState.add_item("dog_homage", 1)
				GameState.notification_posted.emit("Received: Hand-Written Homage", "Post Pete's homage on Andrew Jackson's empty doghouse beside Smiley's corral!", false)
				return "*pulls a folded scrap of brown camp paper and a brass tack from his flannel pocket* Say, friend—I can't leave my sluice box unguarded here by the Big Flume, or claim-jumpers'll clean me out. Would you do an old '49er a kindness? Take this hand-written homage I scribbled for poor little Andrew Jackson and tack it up on his empty doghouse south of Main Street beside Smiley's corral. Come back once it's posted, and I'll let you in on a secret about a hidden cabin back in the pines!"
	return ""

func _check_hiram_chat_purchase(user_text: String) -> String:
	var low := user_text.to_lower()
	var wants_buy := false
	for bw in ["buy", "purchase", "i'll take", "ill take", "give me", "sell me", "get some", "get a ", "need some", "want some", "want a ", "take one", "take it", "buy it", "buy one"]:
		if low.find(bw) != -1:
			wants_buy = true
			break

	var item_keywords := [
		{"id": "quail_shot", "keys": ["quail shot", "birdshot", "quail", "shot", "pellet", "lead"]},
		{"id": "gold_pan", "keys": ["gold pan", "pan"]},
		{"id": "cornmeal", "keys": ["cornmeal", "meal"]},
		{"id": "tobacco", "keys": ["tobacco", "plug"]},
		{"id": "candle", "keys": ["candle", "tallow"]},
		{"id": "compass", "keys": ["compass"]}
	]
	if low.find("teaspoon") != -1 or low.find("tea-spoon") != -1 or low.find("spoon") != -1:
		return "Sorry, friend—I'm completely sold out of tin teaspoons till the next freight wagon arrives from Sonora! Try checking inside Angel's Tavern next door—Old Gus mentioned somebody left a tin teaspoon sitting on the far right end of his bar."
	var matched_id := ""
	for entry in item_keywords:
		var item_id := String(entry["id"])
		var keys: Array = entry["keys"]
		for k in keys:
			if low.find(String(k)) != -1:
				matched_id = item_id
				break
		if not matched_id.is_empty():
			break

	# Remember what item we were discussing so follow-ups like "how much?" or "I'll buy it" work!
	if not matched_id.is_empty():
		last_item_by_npc["hiram"] = matched_id
	elif wants_buy and (low.find("it") != -1 or low.find("one") != -1 or low.find("that") != -1):
		matched_id = String(last_item_by_npc.get("hiram", ""))

	# Price question ("how much is quail shot?" or "how much is it?")
	if not wants_buy and (low.find("how much") != -1 or low.find("price") != -1 or low.find("cost") != -1):
		var target_id := matched_id if not matched_id.is_empty() else String(last_item_by_npc.get("hiram", ""))
		if not target_id.is_empty() and GameState.ITEMS.has(target_id):
			var pinfo: Dictionary = GameState.ITEMS[target_id]
			return "A %s runs $%d right off my shelf—%s Just say 'I'll buy it' or click 'Browse Store'!" % [
				String(pinfo["name"]), int(pinfo["price"]), String(pinfo["desc"])
			]
		return "Fair camp prices all around: Tallow Candles ($1), Quail Shot ($2), Virginia Tobacco ($2), Cornmeal ($3), Gold Pans ($4), and Brass Compasses ($5). Click 'Browse Store' or tell me what you'd like to buy!"

	if not wants_buy or matched_id.is_empty():
		return ""

	var info: Dictionary = GameState.ITEMS[matched_id]
	var price: int = int(info["price"])
	var item_name := String(info["name"])
	if GameState.buy_item(matched_id):
		GameState.notification_posted.emit("Bought: " + item_name, "Added to your satchel.", false)
		return "*weighs it squarely on his brass scale and slides it across the counter* There you are—one %s for $%d, tucked right into your satchel! Need anything else, or click 'Browse Store' to look over the rest of my shelves." % [item_name, price]
	return "That %s runs $%d, friend, and your pocket's a bit light right now (you've got $%d). Click 'Browse Store' if you'd like to sell back any unused goods at full price." % [item_name, price, GameState.money]

func _select_progressive_twain_chunk(user_text: String, retrieved: Array) -> String:
	var low := user_text.to_lower()

	if low.find("huck") != -1 or low.find("finn") != -1 or low.find("raft") != -1 or low.find("sivilization") != -1 or low.find("hemingway") != -1:
		return "bio_huckleberry_finn"
	if low.find("tom") != -1 or low.find("sawyer") != -1 or low.find("whitewash") != -1 or low.find("fence") != -1:
		return "bio_tom_sawyer"
	if low.find("virginia") != -1 or low.find("nevada") != -1 or low.find("journal") != -1 or low.find("newspaper") != -1 or low.find("reporter") != -1 or low.find("enterprise") != -1 or low.find("silver") != -1 or low.find("duel") != -1:
		return "bio_virginia_city_journalist"
	if low.find("mississippi") != -1 or low.find("childhood") != -1 or low.find("boyhood") != -1 or low.find("hannibal") != -1 or low.find("missouri") != -1 or low.find("river") != -1 or low.find("steamboat") != -1 or low.find("pilot") != -1 or low.find("fathom") != -1 or low.find("clemens") != -1 or low.find("samuel") != -1 or low.find("pen name") != -1 or low.find("mark twain") != -1:
		return "bio_mississippi_childhood"

	var asks_books := false
	for kw in ["book", "novel", "work", "wrote", "written", "write", "publish", "story", "stories", "author", "else", "other", "another"]:
		if low.find(kw) != -1:
			asks_books = true
			break
	if asks_books:
		if not GameState.unlocked_achievements.has("twain_tom_sawyer"):
			return "bio_tom_sawyer"
		elif not GameState.unlocked_achievements.has("twain_huck_finn"):
			return "bio_huckleberry_finn"
		else:
			return "bio_other_works"

	var asks_bio := false
	for kw in ["who are you", "your name", "about yourself", "where are you from", "your life", "biography", "past", "background", "career", "before", "travel", "job", "what do you do", "suit", "pipe"]:
		if low.find(kw) != -1:
			asks_bio = true
			break
	if asks_bio:
		if not GameState.unlocked_achievements.has("twain_mississippi"):
			return "bio_mississippi_childhood"
		elif not GameState.unlocked_achievements.has("twain_virginia_city"):
			return "bio_virginia_city_journalist"
		elif not GameState.unlocked_achievements.has("twain_tom_sawyer"):
			return "bio_tom_sawyer"
		elif not GameState.unlocked_achievements.has("twain_huck_finn"):
			return "bio_huckleberry_finn"

	if retrieved.size() > 0:
		return String(retrieved[0]["chunk"]["id"])
	return ""

func _find_chunk_by_id(cid: String) -> Dictionary:
	for c in chunks:
		if String(c.get("id", "")) == cid:
			return c
	return {}

func _evaluate_knowledge_triggers(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> void:
	var low := user_text.to_lower()

	if not forced_id.is_empty():
		var fc := _find_chunk_by_id(forced_id)
		if not fc.is_empty():
			for u in fc.get("unlocks", []):
				GameState.unlock_achievement(String(u))

	if retrieved.size() > 0 and float(retrieved[0]["score"]) >= 2.2:
		var top_chunk: Dictionary = retrieved[0]["chunk"]
		var speakers: Array = top_chunk.get("speakers", [])
		if speakers.has(npc_id) or float(retrieved[0]["score"]) >= 4.0:
			for u in top_chunk.get("unlocks", []):
				var u_str := String(u)
				if u_str.begins_with("twain_") and npc_id != "twain":
					continue
				GameState.unlock_achievement(u_str)

	if npc_id == "wheeler" and (low.find("leonidas") != -1 or low.find("reverend") != -1 or low.find("minister") != -1):
		GameState.unlock_achievement("know_leonidas")
	# The Leonidas W. Smiley Mystery side-quest milestones!
	var asks_leonidas := low.find("leonidas") != -1 or (low.find("same") != -1 and low.find("smiley") != -1) or (low.find("reverend") != -1 and low.find("smiley") != -1) or (low.find("where") != -1 and low.find("smiley") != -1 and low.find("went") != -1)
	if asks_leonidas:
		if npc_id == "parson":
			GameState.unlock_achievement("mystery_leonidas_parson")
		elif npc_id == "hiram":
			GameState.unlock_achievement("mystery_leonidas_ledger")
		elif npc_id == "smiley":
			GameState.unlock_achievement("mystery_leonidas_smiley")
		elif npc_id == "twain":
			GameState.unlock_achievement("mystery_leonidas_solved")
	# Auto-solve bonus if player gathered all 3 town clues (Parson + Hiram + Smiley)!
	if GameState.unlocked_achievements.has("mystery_leonidas_parson") \
	and GameState.unlocked_achievements.has("mystery_leonidas_ledger") \
	and GameState.unlocked_achievements.has("mystery_leonidas_smiley"):
		GameState.unlock_achievement("mystery_leonidas_solved")
	if low.find("andrew jackson") != -1 or (low.find("bull") != -1 and low.find("pup") != -1) or low.find("hind leg") != -1 or low.find("circular saw") != -1:
		GameState.unlock_achievement("know_andrew_jackson")
	if low.find("fifteen-minute") != -1 or low.find("15-minute") != -1 or (low.find("nag") != -1 and low.find("asthma") != -1) or low.find("mare") != -1:
		GameState.unlock_achievement("know_nag")
	if (low.find("parson") != -1 or npc_id == "parson") and (low.find("wife") != -1 or low.find("sick") != -1 or low.find("two-and-a-half") != -1 or low.find("2.50") != -1):
		GameState.unlock_achievement("know_parson_wife")
	if npc_id == "smiley" and (low.find("cat") != -1 or low.find("kitty") != -1 or low.find("kitten") != -1 or low.find("feline") != -1 or low.find("barrel") != -1):
		GameState.unlock_achievement("know_smiley_cat")
	if low.find("one-eyed cow") != -1 or low.find("yeller") != -1 or low.find("banana") != -1 or low.find("bannanner") != -1:
		GameState.unlock_achievement("know_yellow_cow")
	if low.find("gilded age") != -1 or low.find("war prayer") != -1 or low.find("pudd'nhead") != -1 or low.find("puddnhead") != -1:
		GameState.unlock_achievement("know_gilded_satire")
	if low.find("vernacular") != -1 or low.find("deadpan") != -1 or low.find("frame narrative") != -1 or low.find("microphone") != -1:
		GameState.unlock_achievement("know_vernacular_frame")
	if low.find("archetype") != -1 or low.find("tenderfoot") != -1 or low.find("pedigree") != -1:
		GameState.unlock_achievement("know_archetypes")
	if low.find("douglass") != -1 or low.find("apess") != -1 or low.find("brom bones") != -1 or low.find("ichabod") != -1 or low.find("sivilization") != -1 or low.find("trojan horse") != -1:
		GameState.unlock_achievement("know_moral_lineage")

func _next_rotating_lore(npc_id: String) -> String:
	var deck: Array = NPC_ROTATING_LORE.get(npc_id, [])
	if deck.is_empty():
		return "Fine day in Angel's Camp, stranger—plenty of stories if you keep your ears open."
	var idx: int = int(rotating_index_by_npc.get(npc_id, 0))
	var line := String(deck[idx % deck.size()])
	rotating_index_by_npc[npc_id] = idx + 1
	return line

func _is_pure_open_prompt(user_text: String) -> bool:
	var low := user_text.to_lower().strip_edges()
	var words := _tokenize(low, false)
	if words.size() <= 3:
		for phrase in ["what else", "anything else", "any gossip", "any news", "any rumors", "any clues", "whats new", "what's new", "whats going on", "what's going on", "tell me a story", "gossip", "rumors", "news"]:
			if low.find(phrase) != -1:
				return true
	return false

func _is_followup_question(user_text: String) -> bool:
	var low := user_text.to_lower().strip_edges()
	var words := low.split(" ", false)
	if words.size() > 6:
		return false
	for fp in ["why", "how come", "really", "tell me more", "go on", "and then", "what happened", "what do you mean", "elaborate", "explain", "more about that", "keep going", "continue"]:
		if low == fp or low.begins_with(fp + "?") or low.begins_with(fp + " ") or low == fp + "!":
			return true
	return false

func _answer_contextual_intent(npc_id: String, user_text: String) -> String:
	var low := user_text.to_lower().strip_edges()
	var words := low.split(" ", false)

	# 1. Natural social acknowledgments (thanks, laughter, farewells) — never dump a random script!
	if words.size() <= 5:
		for tw in ["thank", "thanks", "appreciate"]:
			if low.find(tw) != -1:
				match npc_id:
					"twain": return "*tips his corncob pipe politely* My pleasure entirely. Pull up a chair anytime you feel like trading observations."
					"wheeler": return "You're mighty welcome, stranger. Just set right here by the stove whenever you've got another hour to spare."
					"smiley": return "Don't mention it! Come on back anytime you feel like putting forty dollars on the barrelhead."
					"hiram": return "Always happy to oblige a fair customer! Holler if you need supplies or camp news."
					"parson": return "Bless you, friend. May peace walk beside you through Angel's Camp."
					_: return "You're mighty welcome, traveler! Holler anytime you've got another question."
		for bw in ["bye", "goodbye", "see ya", "farewell", "gotta go", "leaving"]:
			if low.find(bw) != -1:
				if npc_id == "wheeler":
					return "Hold on now, don't rush off—I ain't even finished telling you about Smiley's yeller one-eyed cow! Well, good-day to you, stranger."
				elif npc_id == "twain":
					return "*waves gently through a wisp of pipe smoke* Safe travels through Calaveras County—and mind your pockets around Main Street."
				return "Take care out there on Main Street, traveler! Press Leave or Esc whenever you're ready to head back out."
		for lw in ["haha", "lol", "lmao", "funny", "hilarious", "good one"]:
			if low.find(lw) != -1:
				if npc_id == "wheeler":
					return "*blinks earnestly without the faintest hint of a smile* Why, I don't see nothing comical about it, stranger—every word of it's solemn truth!"
				elif npc_id == "twain":
					return "*eyes twinkling* Against the assault of laughter, nothing can stand. What else is on your mind?"
				return "Ha! Glad to give you a chuckle—this camp's full of characters if you keep asking around."

	# 2. Pure short greetings ("hi", "hello", "howdy") — react naturally to live game state!
	if words.size() <= 3:
		var is_greet := false
		for gw in ["hi", "hello", "hey", "howdy", "greetings", "morning", "evening", "afternoon"]:
			if low == gw or low.begins_with(gw + " ") or low.begins_with(gw + ",") or low.begins_with(gw + "!"):
				is_greet = true
				break
		if is_greet:
			if GameState.contest_state == GameState.CONTEST_WON and npc_id != "smiley":
				return "Well howdy, Champion of Calaveras County! Word already flew down Main Street that you bested Jim Smiley and Dan'l Webster for forty dollars! What can I do for you?"
			match npc_id:
				"twain": return "*nods warmly from his porch rocking chair* Evening, explorer. Not many folks find this quiet cabin in the pines. Care to chat about the river, my newspapering days, or the folks down in camp?"
				"wheeler": return "Howdy, stranger! Pull that chair close to the stove—was you inquiring after somebody here in Angel's Camp?"
				"smiley": return "Howdy, stranger! Step right up and look over my little lattice box—or say the word if you're itching for a wager!"
				"hiram": return "Howdy, friend! Welcome to Calaveras General Store. Looking to buy supplies, check prices, or hear the latest camp talk?"
				"parson": return "Good day to you, traveler! Come sit in the shade of the camp-meeting tent—what brings you to Angel's Camp?"
				"gus": return "Howdy! Name your drink—coffee, cider, or sarsaparilla—or ask me anything about Angel's Camp!"
				"pete": return "Howdy! Watch your boots by the creek bank. Ask me about the Big Flume, the trail east, or the folks down on Main Street!"
				_: return "Howdy, stranger! Pull up a chair—what do you want to know about Angel's Camp?"

	# 3. "How are you?" / "What are you doing?"
	if low.find("how are you") != -1 or low.find("how ya doing") != -1 or low.find("how's it going") != -1 or low.find("what are you doing") != -1:
		if GameState.contest_state == GameState.CONTEST_WON and npc_id == "smiley":
			return "Still steaming over five pound of lead quail shot, if you must know! Can't believe you pulled that off right under my nose."
		match npc_id:
			"twain": return "*rocks slowly and taps his pen against his notebook* Doing splendidly—just rocking on this quiet porch under the pines, puffing my corncob pipe, and jotting down how real Americans talk."
			"wheeler": return "Doing mighty fine and peaceful, stranger—just dozing nice and warm beside this iron stove, remembering old times from the winter of '49."
			"smiley": return "Couldn't be livelier! Standing right here with Dan'l Webster in his lattice box, hoping a sport with forty dollars strolls past."
			"hiram": return "Busy keeping my ledger straight and weighing gold dust on the assay scale! Always got time to chat or fetch something off the shelves."
			"parson": return "Blessed and grateful, friend! My dear wife is fully recovered, and I'm preparing Sunday's sermon here beneath the canvas."
			"gus": return "Keeping glasses wiped and the stove stoked! Quiet enough afternoon unless somebody gets Jim Smiley fired up outside."
			"pete": return "Aching knees from crouching over this cold creek, yet still hoping for one decent nugget under the Big Flume!"
			_: return "Nursing an empty pocket after losing another bet to Jim Smiley—otherwise fine as frog's hair!"

	# 4. "Who are you?" / "What is your name?" (Twain's progressive bio handles "who are you?" so it unlocks his milestone!)
	if npc_id != "twain" and (low.find("who are you") != -1 or low.find("your name") != -1 or low.find("introduce yourself") != -1):
		match npc_id:
			"wheeler": return "I'm Simon Wheeler, stranger—been warming this corner by the tavern stove longer than most folks remember."
			"smiley": return "Jim Smiley's the name, friend—fastest man in Calaveras County to match any wager you care to put on the table!"
			"hiram": return "Hiram Briggs, proprietor of Calaveras General Store & Assayer! Everything from cornmeal and gold pans to birdshot and teaspoons, fair prices guaranteed."
			"parson": return "I am Parson Walker, circuit preacher here at the Angel's Camp meeting ground—and, if you ask Brother Smiley, the finest exhorter in the county."
			"gus": return "Old Gus—barkeeper and owner of Angel's Tavern since the '49 rush. Nothing happens in camp without passing across my bar."
			"pete": return "Folks call me Sluice-Box Pete. Been working this bend of Angels Creek since before they started building the Big Flume overhead."
			_: return "Miner Jed—panning paydirt by day, losing poker hands and horse-bets to Jim Smiley by evening!"

	# 5. Outfit / "What are you wearing?" questions (works for EVERY NPC!)
	if low.find("wearing") != -1 or low.find("clothes") != -1 or low.find("outfit") != -1 or low.find("shirt") != -1 or low.find("jeans") != -1 or low.find("hat") != -1:
		match npc_id:
			"twain": return "*brushes a speck of dust off his lapel* An immaculate white linen suit, black string tie, and a humble Missouri corncob pipe—stands out nicely against all this mining-camp flannel and faded denim."
			"smiley": return "*tips his jaunty gambler's derby hat* My lucky burgundy plaid flannel shirt, faded blue denim jeans, brass watch chain, and leather boots—built for standing on Main Street looking for a forty-dollar bet!"
			"wheeler": return "Just my old faded blue-gray flannel work shirt, sturdy leather suspenders, and worn denim jeans—comfortable for dozing beside this warm bar-room stove."
			"hiram": return "My forest-green plaid flannel shirt, leather suspenders, worn denim jeans, and reading spectacles so I don't misread a single figure on my assay ledger."
			"parson": return "A dusty black frontier preacher's frock coat, white clerical collar, dark denim trousers, and my flat-topped black preacher's hat."
			"gus": return "A warm tan plaid flannel shirt, old denim jeans, and my stout canvas barkeeper's apron to keep sarsaparilla foam off my britches."
			"pete": return "Classic red-and-black lumberjack plaid flannel, faded denim jeans, suspenders, and a floppy old slouch hat to keep the Sierra sun off my neck!"
			_: return "My dusty ochre plaid flannel shirt, red bandanna neckerchief, faded denim jeans, and a wide-brimmed miner's hat!"

	# 5b. Direct Twain-specific conversational questions (pipe, white suit, notebook)
	if npc_id == "twain":
		if low.find("white suit") != -1 or (low.find("why") != -1 and low.find("white") != -1):
			return "*brushes a speck of Calaveras dust off his lapel* Every miner in camp wears flannel and faded denim—wearing spotless white is my little joke on respectability. Besides, it keeps a writer from blending into the furniture."
		if low.find("pipe") != -1 or low.find("smoking") != -1 or low.find("tobacco") != -1:
			return "*draws slowly on his corncob pipe* Plain Virginia leaf in a humble Missouri corncob pipe—costs two cents and tastes better than any fancy Eastern cigar. Helps me think while I listen to the camp."
		if low.find("notebook") != -1 or low.find("writing") != -1 or low.find("scribbling") != -1:
			return "*glances down at his ink-stained pages* Jotting down the exact cadence of Simon Wheeler's voice by the stove—plus sketches of a couple of river-town boys I knew back along the Mississippi. Ask me about my stories if you're curious!"

	if npc_id == "smiley" and (low.find("cat") != -1 or low.find("kitty") != -1 or low.find("kitten") != -1 or low.find("feline") != -1):
		return "*chuckles and jerks a thumb toward the oak barrel outside Angel's Tavern* Ha! Sharp eyes, stranger—that sly striped tom-cat perched on Gus's barrel is one of mine! Ain't a rat in Calaveras County dares cross Main Street when he's watching, and if there's ever a cat-fight in camp, you know good and well I'll match any wager on him!"

	# 6. Old Gus serving drinks!
	if npc_id == "gus" and (low.find("drink") != -1 or low.find("whiskey") != -1 or low.find("beer") != -1 or low.find("coffee") != -1 or low.find("sarsaparilla") != -1 or low.find("cider") != -1 or low.find("water") != -1 or low.find("pour") != -1):
		return "*slides a cold foaming mug of sarsaparilla and a hot tin cup of camp coffee across the mahogany bar* On the house for a curious traveler! Drink up and ask me whatever you want to know about the folks in here or around Angel's Camp."

	# 7. Spatial / "Where is ___?" directions with LIVE world-state awareness!
	var asks_where := low.find("where") != -1 or low.find("how do i get") != -1 or low.find("how do i find") != -1 or low.find("directions") != -1 or low.find("find the") != -1 or low.find("looking for") != -1
	if asks_where:
		if low.find("store") != -1 or low.find("hiram") != -1 or low.find("grocer") != -1 or low.find("shop") != -1 or low.find("buy") != -1:
			if npc_id == "hiram":
				return "You're standing right inside Calaveras General Store! Click 'Browse Store' above—or just tell me what you'd like to buy."
			return "Calaveras General Store is right on the north side of Main Street, just east of Angel's Tavern—look for the big signboard and Hiram Briggs behind the counter."
		if low.find("tavern") != -1 or low.find("saloon") != -1 or low.find("bar") != -1 or low.find("wheeler") != -1 or low.find("simon") != -1 or low.find("gus") != -1:
			if npc_id in ["wheeler", "gus", "jed"]:
				return "You're right inside Angel's Tavern! Simon Wheeler sits dozing by the iron stove on the left, Old Gus tends the bar straight ahead, and Miner Jed holds court at the poker table."
			return "Angel's Tavern is the big false-front saloon on the north side of Main Street—step right through the swinging batwing doors. Old Simon Wheeler is always dozing by the bar-room stove inside."
		if low.find("twain") != -1 or low.find("stranger") != -1 or low.find("white suit") != -1 or low.find("clemens") != -1 or low.find("author") != -1 or low.find("cabin") != -1:
			if npc_id == "twain":
				return "*smiles wryly from his rocking chair* You found me—tucked away on this quiet cabin porch behind the town."
			if GameState.dog_homage_quest_state == "complete":
				return "Now that Sluice-Box Pete showed you the secret trail past the fallen pines behind Angel's Tavern and the General Store, head north into the woods and you'll find that white-suited gentleman rocking on his cabin porch!"
			return "Folks occasionally spot a sharp-eyed gentleman in a spotless white suit around Angel's Camp, though nobody in town knows where he slips off to—try talking to Sluice-Box Pete out by the Big Flume on Angels Creek; he watches the northern pines all day!"
		if low.find("smiley") != -1 and low.find("leonidas") == -1:
			if npc_id == "smiley":
				return "Right here in front of you, stranger—ready for a bet anytime!"
			if GameState.contest_state == GameState.CONTEST_FETCHING:
				return "Just saw Jim Smiley hurrying east across the wooden creek bridge toward the frog pond to catch you a frog—he left his little lattice box sitting unguarded right on the crate outside the tavern!"
			return "Jim Smiley's standing right outside on Main Street between Angel's Tavern and the General Store, beside his little wooden lattice box and the Town Notice Board."
		if low.find("pond") != -1 or low.find("swamp") != -1 or low.find("pines") != -1 or low.find("aspen") != -1:
			var extra_p := " Heard somebody cleared out all the sluggish mud-frogs out there, leaving one gleaming champion jumper!" if GameState.pond_cleared_for_champion else ""
			return "Walk east down Main Street across the wooden footbridge over Angels Creek, then bear left up the shaded trail beneath the tall Sierra pines and golden aspens—the Frog Pond and its wooden dock are tucked right at the edge of town!" + extra_p
		if low.find("parson") != -1 or low.find("walker") != -1 or low.find("church") != -1 or low.find("camp-meeting") != -1 or low.find("preacher") != -1:
			if npc_id == "parson":
				return "You've found my camp-meeting tent right here south of Main Street!"
			return "Head straight south across Main Street past the boardwalk—you can't miss Parson Walker's peaked white canvas camp-meeting tent right beside Smiley's corral."
		if low.find("corral") != -1 or low.find("horse") != -1 or low.find("nag") != -1 or low.find("mare") != -1 or low.find("cow") != -1 or low.find("andrew jackson") != -1:
			return "Smiley's split-rail corral is just south of Main Street across from Angel's Tavern—you'll see his wheezing fifteen-minute nag, his yeller one-eyed cow, his rooster, and Andrew Jackson's little wooden marker beside the fence."
		if low.find("flume") != -1 or low.find("creek") != -1 or low.find("pete") != -1:
			return "Walk east along Main Street toward the wooden bridge over Angels Creek, then look north up the creek bank—you'll see the tall unfinished timber Big Flume pouring water down beside Sluice-Box Pete's sluice box."
		if low.find("teaspoon") != -1 or low.find("spoon") != -1:
			return "Hiram's sold out of spoons at the General Store, but Old Gus mentioned somebody left a stamped tin teaspoon sitting right on the far right end of the bar counter inside Angel's Tavern!"
		if low.find("am i") != -1 or low.find("this place") != -1 or low.find("town") != -1:
			return "You're in Angel's Camp, Calaveras County, California—spring of 1850, right in the heart of Gold Rush country! On Main Street you've got Angel's Tavern and Calaveras General Store; south lies Smiley's Corral and Parson Walker's Camp-Meeting; east across Angels Creek are the Big Flume and the shaded Frog Pond."

	# 8. "What year is it?" / "What should I do?" / Money / Contest status (helpful, NEVER spoils puzzle!)
	if low.find("what year") != -1 or low.find("what date") != -1 or low.find("when is") != -1:
		return "Spring of 1850, right here in Angel's Camp! Folks first poured into this ravine in the winter of '49—right before they started building that big wooden flume over Angels Creek."
	if low.find("what should i do") != -1 or low.find("what do i do") != -1 or low.find("how do i win") != -1 or low.find("how do i play") != -1 or low.find("objective") != -1 or low.find("goal") != -1:
		match npc_id:
			"twain": return "*smiles dryly around his pipe* A wise traveler listens carefully to Simon Wheeler's yarn by the stove, explores every corner of Angel's Camp—from the General Store to the shaded pond past the creek—and remembers how a quiet stranger once outwitted a proud gambler."
			"smiley": return "Easy! Look over Dan'l Webster in my lattice box, try a $5 warm-up on Side Wagers if you like, or see if you've got the nerve for a forty-dollar frog match!"
			_: return "Take your time exploring Angel's Camp! Talk to Simon Wheeler and the quiet white-suited traveler inside Angel's Tavern, browse Hiram's General Store, check out Smiley's corral and Parson Walker's tent, and follow the trail east across the bridge to the Frog Pond."
	if low.find("how much money") != -1 or low.find("my money") != -1 or low.find("my score") != -1 or low.find("my points") != -1:
		return "You've got $%d in your pocket and %d scholar's points recorded in your Journal (press J anytime to view your full ledger)!" % [GameState.money, GameState.score]
	if low.find("did i win") != -1 or (low.find("contest") != -1 and GameState.contest_state == GameState.CONTEST_WON):
		if GameState.contest_state == GameState.CONTEST_WON:
			return "You sure did—you walked off with Jim Smiley's forty dollars! Click '★ Victory Certificate' up top anytime, or keep exploring camp for extra literary points."
		return "The big forty-dollar frog contest hasn't been won yet—Jim Smiley's waiting right out on Main Street with Dan'l Webster!"

	# 9. True follow-ups ("why?", "tell me more", "what happened next?") stay locked onto the last topic!
	if _is_followup_question(user_text):
		var last_cid := String(last_chunk_by_npc.get(npc_id, ""))
		if not last_cid.is_empty():
			if not followup_used_by_npc.has(npc_id):
				followup_used_by_npc[npc_id] = {}
			var f_used: Dictionary = followup_used_by_npc[npc_id]
			if not f_used.has(last_cid):
				var lc := _find_chunk_by_id(last_cid)
				var fup := String(lc.get("followup", ""))
				if not fup.is_empty():
					f_used[last_cid] = true
					return fup
		if npc_id == "twain":
			for bio_id in ["bio_mississippi_childhood", "bio_virginia_city_journalist", "bio_tom_sawyer", "bio_huckleberry_finn", "bio_other_works"]:
				var used_t: Dictionary = used_chunks_by_npc.get("twain", {})
				if not used_t.has(bio_id):
					var bc := _find_chunk_by_id(bio_id)
					var rdict: Dictionary = bc.get("responses", {})
					if rdict.has("twain"):
						used_t[bio_id] = true
						used_chunks_by_npc["twain"] = used_t
						last_chunk_by_npc["twain"] = bio_id
						for u in bc.get("unlocks", []):
							GameState.unlock_achievement(String(u))
						return String(rdict["twain"])

	return ""

func _extract_user_topic_phrase(user_text: String) -> String:
	var toks := _tokenize(user_text, false)
	if toks.is_empty():
		return ""
	var keep: Array = []
	for i in range(mini(3, toks.size())):
		keep.append(String(toks[i]))
	return " ".join(keep)

func _contextual_offtopic_reply(npc_id: String, user_text: String) -> String:
	var topic := _extract_user_topic_phrase(user_text)
	var topic_bit := (" about '%s'" % topic) if not topic.is_empty() else ""
	match npc_id:
		"twain":
			return "*puffs his corncob pipe thoughtfully* Can't say I've got much wisdom%s, friend—at least not in 1850 Angel's Camp. Ask me instead about the Mississippi River, my newspapering in Virginia City, the books I'm writing, or the curious human nature inside this saloon." % topic_bit
		"wheeler":
			return "*scratches his bald head earnestly* Well now, stranger, I don't recollect nothing%s—ain't much folks round Angel's Camp talk about that. Now if you ask me about Jim Smiley, his fifteen-minute nag, Andrew Jackson, or Dan'l Webster, I can tell you plenty!" % topic_bit
		"smiley":
			return "Ha! Can't say I know much%s, stranger—unless you want to lay forty dollars on it! Ask me about my little lattice box, Dan'l Webster, my corral animals, or a $5 side wager." % topic_bit
		"hiram":
			return "Afraid I don't stock or hear much%s here in Calaveras County, friend! Ask me about my store goods and prices, the unclaimed letter on my counter, the white-suited traveler, or directions around camp." % topic_bit
		"parson":
			return "I confess I know little%s, traveler, out here in the Sierra foothills. Ask me instead about my congregation, Brother Smiley's wagers, Rev. Leonidas W. Smiley, or the quiet frog pond across the creek." % topic_bit
		"gus":
			return "Can't help you much%s across this bar, traveler—though I know plenty about Angel's Tavern, old Simon Wheeler, that white-suited gentleman in the corner booth, and where everything sits in town!" % topic_bit
		"pete":
			return "Never heard tell of nothing%s up here by Angels Creek, friend! Ask me about the unfinished Big Flume, the '49 rush, Jim Smiley, or the trail to the frog pond." % topic_bit
		_:
			return "Beats me%s, stranger—I'm just a Calaveras miner! Ask me about Jim Smiley's animals, the tavern regulars, or the frog pond across the bridge." % topic_bit

func _compose_local_reply(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> String:
	if not used_chunks_by_npc.has(npc_id):
		used_chunks_by_npc[npc_id] = {}
	if not followup_used_by_npc.has(npc_id):
		followup_used_by_npc[npc_id] = {}
	var used: Dictionary = used_chunks_by_npc[npc_id]
	var f_used: Dictionary = followup_used_by_npc[npc_id]

	# 1. Check direct contextual intents first (follow-ups, greetings, directions, prices, live world state, identity)
	var intent_reply := _answer_contextual_intent(npc_id, user_text)
	if not intent_reply.is_empty():
		return intent_reply

	# 2. If a progressive Twain chunk was explicitly chosen, use it (or its followup if already spoken!)
	if not forced_id.is_empty():
		var fc := _find_chunk_by_id(forced_id)
		var resps: Dictionary = fc.get("responses", {})
		if resps.has(npc_id):
			last_chunk_by_npc[npc_id] = forced_id
			if used.has(forced_id) and not f_used.has(forced_id) and not String(fc.get("followup", "")).is_empty():
				f_used[forced_id] = true
				return String(fc.get("followup", ""))
			used[forced_id] = true
			return String(resps[npc_id])

	# 3. Prefer a matching RAG chunk that this NPC hasn't already spoken!
	for item in retrieved:
		var score: float = float(item["score"])
		if score < 1.1:
			continue
		var c: Dictionary = item["chunk"]
		var cid := String(c.get("id", ""))
		var resps: Dictionary = c.get("responses", {})
		if resps.has(npc_id) and not used.has(cid):
			used[cid] = true
			last_chunk_by_npc[npc_id] = cid
			return String(resps[npc_id])

	# 4. If the player asked again about a matched topic, give its deeper followup elaboration instead of repeating or jumping scripts!
	for item2 in retrieved:
		var score2: float = float(item2["score"])
		if score2 < 1.4:
			continue
		var c2: Dictionary = item2["chunk"]
		var cid2 := String(c2.get("id", ""))
		var resps2: Dictionary = c2.get("responses", {})
		if resps2.has(npc_id):
			last_chunk_by_npc[npc_id] = cid2
			var fup2 := String(c2.get("followup", ""))
			if not fup2.is_empty() and not f_used.has(cid2):
				f_used[cid2] = true
				return fup2
			return String(resps2[npc_id])

	# 5. If another NPC's chunk strongly matched (>= 2.5), synthesize a grounded in-character answer from the chunk's followup/text!
	if retrieved.size() > 0 and float(retrieved[0]["score"]) >= 2.5:
		var top_c: Dictionary = retrieved[0]["chunk"]
		var top_id := String(top_c.get("id", ""))
		last_chunk_by_npc[npc_id] = top_id
		var top_fup := String(top_c.get("followup", ""))
		if not top_fup.is_empty():
			return top_fup
		return String(top_c.get("text", ""))

	# 6. Only rotate camp lore when the player actually asked an open-ended gossip/news/story prompt!
	if _is_pure_open_prompt(user_text):
		return _next_rotating_lore(npc_id)

	# 7. Otherwise, genuinely acknowledge the player's specific topic in character instead of dumping an unrelated script!
	return _contextual_offtopic_reply(npc_id, user_text)

const NPC_APPEARANCE := {
	"twain": "Wearing an immaculate white linen suit, black string tie, wild white hair, bushy walrus mustache, sitting in a wooden rocking chair on the porch of a secluded log cabin hidden in the pine woods behind Angel's Camp, smoking a corncob pipe with your ink notebook and brass mug on the little side table.",
	"wheeler": "Bald-headed, stout, gentle-faced old man wearing a faded blue-gray flannel work shirt, suspenders, and old blue denim jeans, dozing by Angel's Tavern's iron stove.",
	"smiley": "Wearing a burgundy plaid flannel shirt, faded blue denim jeans, brass watch chain, leather boots, and a jaunty black derby hat, standing on Main Street beside Dan'l Webster's little wooden lattice box.",
	"hiram": "Wearing a forest-green plaid flannel shirt, suspenders, worn denim jeans, and spectacles behind the Calaveras General Store counter (where an unclaimed letter to Rev. L. W. Smiley sits).",
	"parson": "Wearing a dusty black circuit-preacher frock coat, white collar, dark denim trousers, and a tall flat-topped black hat beneath the canvas camp-meeting tent south of Main Street.",
	"gus": "Wearing a tan plaid flannel shirt, old denim jeans, and a canvas barkeeper's apron behind the mahogany bar of Angel's Tavern.",
	"pete": "Wearing a red-and-black lumberjack plaid flannel shirt, suspenders, old faded denim jeans, and a floppy slouch prospector hat beside Angels Creek and the unfinished Big Flume.",
	"jed": "Wearing an ochre plaid flannel shirt, red neckerchief bandanna, faded denim jeans, and a dusty miner's hat at the poker table inside Angel's Tavern."
}

func _build_llm_prompt(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> Dictionary:
	var persona: Dictionary = NPC_PERSONAS.get(npc_id, {"name": npc_id, "role": "Townsperson", "voice": "1850s Gold Rush local"})
	var appearance := String(NPC_APPEARANCE.get(npc_id, "1850s Gold Rush flannel shirt and denim jeans."))
	var context_block := ""
	var added_ids: Dictionary = {}

	if not forced_id.is_empty():
		var fc := _find_chunk_by_id(forced_id)
		if not fc.is_empty():
			added_ids[forced_id] = true
			context_block += "- [%s]: %s\n" % [String(fc.get("title", "")), String(fc.get("text", ""))]

	for item in retrieved:
		var c: Dictionary = item["chunk"]
		var cid := String(c.get("id", ""))
		if added_ids.has(cid):
			continue
		added_ids[cid] = true
		context_block += "- [%s]: %s\n" % [String(c.get("title", "")), String(c.get("text", ""))]

	if context_block.is_empty():
		context_block = "- [Setting]: Spring of 1850 in Angel's Camp, Calaveras County, California (Gold Rush mining camp). Locations: Angel's Tavern, Calaveras General Store, Smiley's Corral, Parson Walker's Camp-Meeting, the unfinished Big Flume on Angels Creek, and the shaded Frog Pond east across the bridge under pines and aspens.\n"

	var live_state := "Player has $%d. Contest status: %s. Pond cleared for champion jumper: %s. Andrew Jackson doghouse homage quest: %s. Lost straddle-bug poster status: %s (if lost, do NOT reveal it is sleeping in the covered wagon!)." % [
		GameState.money, GameState.contest_state, str(GameState.pond_cleared_for_champion), GameState.dog_homage_quest_state, GameState.bug_quest_state
	]

	var world_overview := (
		"ANGEL'S CAMP (Spring 1850, Calaveras County, CA — Sierra Nevada Gold Rush): "
		+ "Main Street has Angel's Tavern (Simon Wheeler by the stove, Old Gus behind the bar with a spare tin teaspoon on the right end, Miner Jed at cards, and Jim Smiley's sly striped tom-cat perched on an oak barrel right outside the tavern door), "
		+ "Jim Smiley outside beside his little wooden lattice box holding his educated frog Dan'l Webster, "
		+ "Calaveras General Store (Hiram Briggs sells cornmeal $3, gold pan $4, compass $5, tobacco $2, quail shot $2, candle $1 — sold out of teaspoons! — and holds an unclaimed letter to Rev. Leonidas W. Smiley). "
		+ "Hidden behind a dense fallen-pine thicket north of town (ONLY accessible AFTER completing Sluice-Box Pete's Andrew Jackson doghouse homage quest!): a secluded log cabin where an elusive stranger in a white suit (secretly Mark Twain) sits rocking on the porch. CRITICAL: if dog_homage_quest_state != 'complete', NEVER reveal the cabin's location—only suggest talking to Sluice-Box Pete out by the Big Flume! "
		+ "South of Main Street: Smiley's Corral (fifteen-minute nag, yeller one-eyed cow with a short banana-shaped stump tail, rooster, two fence birds, Andrew Jackson's wooden memorial) and Parson Walker's camp-meeting tent. "
		+ "East across the Angels Creek footbridge: the unfinished Big Flume (Sluice-Box Pete) and the shaded Frog Pond beneath tall pines and trembling golden aspens."
	)
	var twain_guidance := ""
	if npc_id == "twain":
		twain_guidance = (
			"\nSPECIAL CHARACTER FACTS (share naturally ONLY when relevant to what the player asks—never dump all four at once!): "
			+ "Your real name is Samuel Langhorne Clemens ('Mark Twain' = two fathoms / twelve feet deep in Mississippi steamboat slang). "
			+ "Four key milestones the player can uncover through natural conversation: "
			+ "(1) childhood along the Mississippi River in Hannibal, Missouri, "
			+ "(2) failing at silver mining and working as a journalist in Virginia City, Nevada (Territorial Enterprise), "
			+ "(3) your story about Tom Sawyer (whitewashing Aunt Polly's fence), "
			+ "(4) your book Adventures of Huckleberry Finn (Huck, Jim, 'sivilization', slavery & moral conscience)."
		)

	var length_rule := "1. ALWAYS directly, warmly, and vividly answer whatever the player actually asked (in 2 to 4 natural, in-character sentences). Never ignore or dodge their question!\n"
	if npc_id == "wheeler":
		length_rule = "1. YOU ARE SIMON WHEELER — DEADPAN HILARIOUS AND FAMOUSLY LONG-WINDED! Always answer what the player asked, then launch right into a gloriously funny, long, meandering 7-to-11-sentence rambling yarn in Mark Twain's gentle, monotonous 1850s mining-camp dialect! Make the stories absurdly comical precisely because you tell ridiculous tall tales (about the winter of '49 or spring of '50 afore the big flume was finished, Jim Smiley's wheezing fifteen-minute nag, poor Andrew Jackson the bull-pup, educated Dan'l Webster, Parson Walker's sick wife, straddle-bugs to Mexico, or the yeller one-eyed cow with a short stump tail like a bannanner) with the grave, solemn sincerity of a preacher reading Scripture. Never give a short answer and NEVER crack a smile!\n"

	var system_prompt := (
		"You are roleplaying as %s (%s) in 1850 Gold-Rush Angel's Camp, Calaveras County, California, inside an educational game based on Mark Twain's 'The Celebrated Jumping Frog of Calaveras County'.\n"
		+ "Your appearance & surroundings: %s\n"
		+ "Voice & style: %s\n"
		+ "Town geography & facts: %s%s\n"
		+ "Live game state: %s\n"
		+ "CRITICAL GAMEPLAY RULES:\n"
		+ length_rule
		+ "2. Ground story, biography, and literary details in the retrieved context and facts above; improvise naturally in character for everyday questions about life, food, weather, clothes, or opinions.\n"
		+ "3. NEVER spoil or hint at the unprompted story puzzle! Do NOT tell the student to ask Smiley for a frog, and do NOT tell them to feed quail shot to Dan'l Webster.\n"
		+ "4. Stay fully immersed in 1850 California—witty, lively, and human.\n\n"
		+ "RETRIEVED KNOWLEDGE CONTEXT:\n%s"
	) % [String(persona["name"]), String(persona["role"]), appearance, String(persona["voice"]), world_overview, twain_guidance, live_state, context_block]

	var history: Array = conversation_history.get(npc_id, [])
	var recent_slice: Array = history.slice(maxi(0, history.size() - 8), history.size())
	return {
		"system": system_prompt,
		"recent": recent_slice,
		"user_text": user_text
	}

func _call_ollama(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> void:
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		_http.cancel_request()
	var prompt_data := _build_llm_prompt(npc_id, user_text, retrieved, forced_id)
	var messages: Array = [{"role": "system", "content": prompt_data["system"]}]
	for msg in prompt_data["recent"]:
		messages.append({
			"role": "user" if msg["role"] == "user" else "assistant",
			"content": msg["text"]
		})
	var body := JSON.stringify({
		"model": GameState.ollama_model,
		"messages": messages,
		"stream": false
	})
	_pending_request = {
		"provider": "ollama",
		"npc_id": npc_id,
		"user_text": user_text,
		"retrieved": retrieved,
		"forced_id": forced_id
	}
	var err := _http.request(GameState.ollama_url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)
	if err != OK:
		_fallback_to_local("Ollama unavailable — using Local RAG")

func _call_gemini(npc_id: String, user_text: String, retrieved: Array, forced_id: String, proxy_override: String = "") -> void:
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		_http.cancel_request()
	var prompt_data := _build_llm_prompt(npc_id, user_text, retrieved, forced_id)
	var contents: Array = []
	for msg in prompt_data["recent"]:
		var role_str := "user" if String(msg["role"]) == "user" else "model"
		var msg_text := String(msg["text"])
		# Gemini REST API requires contents to start with "user" and strictly alternate user/model roles
		if contents.is_empty() and role_str != "user":
			continue
		if not contents.is_empty() and String(contents[contents.size() - 1]["role"]) == role_str:
			var prev_parts: Array = contents[contents.size() - 1]["parts"]
			prev_parts[0]["text"] = String(prev_parts[0]["text"]) + "\n" + msg_text
		else:
			contents.append({
				"role": role_str,
				"parts": [{"text": msg_text}]
			})
	if contents.is_empty():
		contents.append({
			"role": "user",
			"parts": [{"text": user_text}]
		})
	var gen_cfg: Dictionary = {
		"temperature": 0.78,
		"maxOutputTokens": 500
	}
	if GameState.gemini_model.find("2.5") != -1 and proxy_override.is_empty():
		gen_cfg["thinkingConfig"] = {"thinkingBudget": 0}
	var payload := {
		"system_instruction": {
			"parts": [{"text": prompt_data["system"]}]
		},
		"contents": contents,
		"generationConfig": gen_cfg
	}
	var url := proxy_override
	if url.is_empty():
		url = "https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s" % [
			GameState.gemini_model.strip_edges(),
			GameState.gemini_api_key.strip_edges()
		]
	_pending_request = {
		"provider": "proxy" if not proxy_override.is_empty() else "gemini",
		"npc_id": npc_id,
		"user_text": user_text,
		"retrieved": retrieved,
		"forced_id": forced_id
	}
	var err := _http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		_fallback_to_local("AI request failed — using Local RAG")

func _on_http_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _pending_request.is_empty():
		return
	var req := _pending_request
	_pending_request = {}

	var text_body := body.get_string_from_utf8()
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		var err_detail := ""
		var err_parsed: Variant = JSON.parse_string(text_body)
		if err_parsed is Dictionary and err_parsed.has("error"):
			var err_obj: Variant = err_parsed["error"]
			if err_obj is Dictionary:
				err_detail = " (" + String(err_obj.get("status", err_obj.get("message", ""))).left(42) + ")"
		_fallback_to_local("%s error HTTP %d%s — Local RAG" % [String(req["provider"]).capitalize(), response_code, err_detail], req)
		return

	var parsed: Variant = JSON.parse_string(text_body)
	if not (parsed is Dictionary):
		_fallback_to_local("Invalid LLM JSON — Local RAG", req)
		return

	var reply_text := ""
	if req["provider"] == "ollama":
		var msg: Variant = parsed.get("message", {})
		if msg is Dictionary:
			reply_text = String(msg.get("content", "")).strip_edges()
	elif req["provider"] == "gemini" or req["provider"] == "proxy":
		var cands: Variant = parsed.get("candidates", [])
		if cands is Array and cands.size() > 0:
			var content: Variant = cands[0].get("content", {})
			if content is Dictionary:
				var parts: Variant = content.get("parts", [])
				if parts is Array:
					for pt in parts:
						if pt is Dictionary and not bool(pt.get("thought", false)):
							var piece := String(pt.get("text", "")).strip_edges()
							if not piece.is_empty():
								reply_text += (("\n" if not reply_text.is_empty() else "") + piece)

	if reply_text.is_empty():
		_fallback_to_local("Empty LLM reply — Local RAG", req)
		return

	var npc_id := String(req["npc_id"])
	if npc_id == "twain":
		_scan_twain_reply_for_milestones(reply_text)

	conversation_history[npc_id].append({"role": "npc", "text": reply_text})
	var label := "Ollama RAG" if req["provider"] == "ollama" else "Gemini RAG"
	response_ready.emit(npc_id, reply_text, req["retrieved"], label)

func _scan_twain_reply_for_milestones(reply_text: String) -> void:
	var low := reply_text.to_lower()
	if low.find("mississippi") != -1:
		GameState.unlock_achievement("twain_mississippi")
	if low.find("virginia city") != -1 or low.find("territorial enterprise") != -1:
		GameState.unlock_achievement("twain_virginia_city")
	if low.find("tom sawyer") != -1:
		GameState.unlock_achievement("twain_tom_sawyer")
	if low.find("huckleberry finn") != -1 or low.find("huck finn") != -1:
		GameState.unlock_achievement("twain_huck_finn")

func _fallback_to_local(reason: String, req_override: Dictionary = {}) -> void:
	var req := req_override if not req_override.is_empty() else _pending_request
	_pending_request = {}
	if req.is_empty():
		return
	var npc_id := String(req["npc_id"])
	var reply := _compose_local_reply(npc_id, String(req["user_text"]), req["retrieved"], String(req["forced_id"]))
	conversation_history[npc_id].append({"role": "npc", "text": reply})
	response_ready.emit(npc_id, reply, req["retrieved"], reason)
