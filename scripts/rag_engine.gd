extends Node
class_name RAGEngine

signal response_ready(npc_id: String, reply_text: String, retrieved_chunks: Array, mode_used: String)
signal smiley_sent_for_frog()
signal contest_requested()
signal side_wagers_requested()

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
	"help": ["gossip", "directions", "town", "stranger", "pond"]
}

const NPC_PERSONAS := {
	"wheeler": {
		"name": "Simon Wheeler",
		"role": "Good-natured, garrulous old local dozing by the tavern's iron bar-room stove",
		"voice": "Monotonous, earnest, completely deadpan 1850s California mining-camp vernacular. Never smiles at his own jokes; treats Jim Smiley and his critters as men of transcendent genius. Never gives hints on how to beat Smiley.",
		"greeting": "Howdy, stranger. Set yourself down right here by the stove—it's warm and peaceful. Ain't much folks come through Angel's Camp from back East these days. Was you looking for somebody in particular?"
	},
	"smiley": {
		"name": "Jim Smiley",
		"role": "Angel's Camp's famous inveterate gambler holding a little lattice box",
		"voice": "Restless, proud, folksy Gold Rush gambler who loves to bet on anything and brags casually about his educated frog Dan'l Webster. NEVER suggests getting a frog unless the player asks or says they don't have a frog, and NEVER mentions quail shot.",
		"greeting": "Evenin', stranger! *taps a small wooden lattice box beside him* You look like a feller with an eye for sport. Care to see what I've got in this little box?"
	},
	"twain": {
		"name": "Stranger in White",
		"role": "A sharp-eyed traveler in an immaculate white suit smoking a corncob pipe in the tavern's dim corner booth (secretly Mark Twain / Samuel Clemens)",
		"voice": "Dry, witty, observant, gently satirical, puffing his corncob pipe. Speaks naturally about his life along the Mississippi River, his Virginia City journalism, his books (Tom Sawyer, Huckleberry Finn, etc.), and American literature ONLY when conversation turns toward those subjects. Never breaks character to give puzzle hints.",
		"greeting": "*exhales a slow ring of pipe smoke from the dim corner booth* Evening. Pull up a chair if you're looking for a quieter corner of Angel's Camp. A man can learn more about the human race in one hour inside a mining-camp saloon than in ten years of polite parlor society."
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
		"Want the latest camp talk? Earlier today a sharp-eyed gentleman in a spotless white suit came in buying tobacco for a corncob pipe. Spoke with a Mississippi River drawl and mentioned writing for a newspaper in Virginia City before slipping into the back corner booth of Angel's Tavern!",
		"If you're exploring Angel's Camp, take the Main Street bridge east across Angels Creek and bear left up the dirt trail—tucked beneath tall pines and golden aspens at the edge of town is a peaceful frog pond most travelers walk right past.",
		"As for my shelves, I stock everything from cornmeal and gold pans to tallow candles, tin teaspoons ($1), and heavy little pouches of fine lead quail shot ($2)—folks hunt mountain quail up near the pines, and I buy back anything unused at full price.",
		"Keep your wits about you around Jim Smiley outside! That man's so obsessed with landing a forty-dollar wager on his educated frog Dan'l Webster that if a stranger hasn't got a frog of his own, Smiley's reckless enough to drop everything just to make the bet happen.",
		"Ever noticed old Simon Wheeler dozing by the stove next door at Angel's Tavern? Folks say if you ask him about a Reverend Leonidas W. Smiley, you'll be sitting there till next Tuesday listening to his deadpan stories about Jim Smiley's horse, bull-pup, and frog.",
		"Running an assay scale teaches you the difference between solid gold and gilded iron—cheap metal painted shiny to fool Eastern tenderfoots. Half the fortunes chased in this '49 rush are pure confidence games!"
	],
	"parson": [
		"You'd scarcely believe it, friend—when my dear wife was gravely ill and finally began recovering by Providence, Brother Smiley looked me dead in the eye and blurted out, 'Well, I'll risk two-and-a-half that she don't, anyway!' He meant no cruelty—the man simply cannot help betting on everything!",
		"I spoke earlier with a remarkably keen traveler resting in the back corner of Angel's Tavern—dressed all in white, puffing a corncob pipe, with a wild shock of white hair. He had piercing thoughts about 'civilized' hypocrisy versus genuine human decency. Do go speak with him!",
		"When you want peace from the racket of Main Street, cross the wooden footbridge east over Angels Creek and follow the trail north-east. Under the tall Sierra pines and trembling golden aspens lies a serene frog pond—a true sanctuary.",
		"Right beside my meeting ground sits Smiley's corral—you can hear his wheezing 'fifteen-minute nag' coughing in the dust—and just beyond the fence is the wooden marker I carved for his poor little bull-pup, Andrew Jackson, whose heart broke after an unfair fight.",
		"Out here on the frontier, church clothes and fancy vocabularies don't make a person righteous. Writers like William Apess and Frederick Douglass exposed how polite 'civilization' can hide cruelty—and laughter often pierces hypocrisy faster than a stern sermon.",
		"If somebody from back East told you to look up a 'Rev. Leonidas W. Smiley,' let me save you the search: no such minister ever preached in Calaveras County! Ask old Simon Wheeler inside the tavern about him anyway—you'll see why your friend sent you!"
	],
	"gus": [
		"See that quiet gentleman in the immaculate white suit back in the dim corner booth? Keeps a little notebook beside his mug, puffs a corncob pipe, and drifted over from Virginia City, Nevada. Ask him about his riverboat days or the stories he's writing!",
		"Old Simon Wheeler's been dozing by that iron stove since the winter of '49. Mention 'Leonidas Smiley' or 'Jim Smiley' to him and watch a deadpan master take over the whole room without cracking a smile.",
		"Somebody left a stamped tin teaspoon sitting right on the far right end of my mahogany bar counter—you're welcome to pocket it if you've a use for a spoon!",
		"Jim Smiley's right outside on Main Street with that wooden lattice box of his. I've seen his frog Dan'l Webster spring right off these tavern floorboards to snatch a fly off my counter! Honest jump for honest jump, nobody beats Dan'l.",
		"Want to see the rest of Angel's Camp? Hiram Briggs runs the General Store right next door, Sluice-Box Pete pans up by the unfinished Big Flume on Angels Creek, Parson Walker preaches south of the road, and across the creek bridge lies the shaded frog pond under the pines and aspens."
	],
	"jed": [
		"I'll give you one piece of free advice: don't bet straight up against Jim Smiley's animals! His wheezing fifteen-minute nag coughed her way past my bay gelding at the finish line, and his bull-pup Andrew Jackson beat every dog in camp till somebody brought in a dog with no hind legs!",
		"That quiet feller in the white suit over in the corner booth? Never touches a poker hand—just puffs his corncob pipe and scribbles down every tall tale Simon Wheeler tells. Swear he's going to put half of Calaveras County in a book!",
		"Smiley's out front on Main Street right now boasting he'll risk forty dollars that Dan'l Webster can outjump any frog in Calaveras County. Trouble is, nobody visiting town happens to have a frog on 'em!",
		"If you want a quiet walk away from the card tables, head east across the wooden creek bridge and follow the trail under the tall pines and yellow aspens—the frog pond out there is thick with lily pads and bullfrogs."
	],
	"pete": [
		"See that unfinished wooden Big Flume hanging over Angels Creek? That's how old Simon Wheeler dates everything—Jim Smiley showed up in the winter of '49 or spring of '50 afore that flume was finished!",
		"Just across the Main Street bridge and north-east along the shaded trail sits a hidden frog pond under the Sierra pines and trembling aspens. That's the very marsh where Jim Smiley slops around in the mud whenever he needs a fresh frog!",
		"Met a strange, spotless gentleman in a white suit wandering near the creek earlier—told me he went bust trying to mine silver in Nevada before taking up journalism in Virginia City. Last I saw, he ducked inside Angel's Tavern.",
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
var rotating_index_by_npc: Dictionary = {} # npc_id -> int

var _http: HTTPRequest
var _pending_request: Dictionary = {}

func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = 18.0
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

	# 2. Retrieve relevant RAG chunks from knowledge_base.json
	var retrieved := retrieve(trimmed, npc_id, 4)

	# 3. Evaluate Mark Twain Easter Egg & Literary Knowledge triggers
	var forced_twain_chunk_id := ""
	if npc_id == "twain":
		forced_twain_chunk_id = _select_progressive_twain_chunk(trimmed, retrieved)
	_evaluate_knowledge_triggers(npc_id, trimmed, retrieved, forced_twain_chunk_id)

	# 4. Route to chosen Hybrid RAG backend
	if GameState.rag_mode == "ollama":
		_call_ollama(npc_id, trimmed, retrieved, forced_twain_chunk_id)
	elif GameState.rag_mode == "gemini" and not GameState.gemini_api_key.strip_edges().is_empty():
		_call_gemini(npc_id, trimmed, retrieved, forced_twain_chunk_id)
	else:
		var reply := _compose_local_reply(npc_id, trimmed, retrieved, forced_twain_chunk_id)
		conversation_history[npc_id].append({"role": "npc", "text": reply})
		response_ready.emit(npc_id, reply, retrieved, "Local Offline RAG")

func _check_smiley_gameplay_triggers(user_text: String) -> String:
	var low := user_text.to_lower()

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
		if GameState.money < 40:
			return "Hold up there—I'd gladly go fetch you a frog, stranger, but you're short of the forty-dollar wager! You've only got $%d on you. Hiram over at the General Store buys back goods at full price if you need to raise cash." % GameState.money
		GameState.adjust_money(-40)
		GameState.wager_on_table = 40
		GameState.unlock_achievement("story_ask_frog")
		GameState.set_contest_state(GameState.CONTEST_FETCHING)
		smiley_sent_for_frog.emit()
		return "That's all right—that's all right! If you'll hold my box a minute and set your forty dollars right here along with mine, I'll go down to the swamp and get you a frog! *sets his forty dollars down, leaves the little lattice box on the crate, and hurries east toward the swamp*"

	if low.find("box") != -1 or (low.find("what") != -1 and (low.find("got") != -1 or low.find("inside") != -1 or low.find("carrying") != -1)):
		return "*sorter indifferent like* It might be a parrot, or it might be a canary, maybe—but it ain't; it's only just a frog. Good enough for one thing, though: I'll risk forty dollars he can outjump any frog in Calaveras County."

	if low.find("point") != -1 or low.find("p'int") != -1 or low.find("any other frog") != -1 or low.find("better") != -1 or low.find("ordinary") != -1:
		return "Maybe you don't see no p'ints about him, and maybe you do! Maybe you understand frogs, and maybe you ain't only an amateur, as it were. Anyways, I've got my opinion, and I'll risk forty dollars he can outjump any frog in Calaveras County."

	if low.find("leonidas") != -1 or (low.find("same") != -1 and low.find("smiley") != -1) or (low.find("reverend") != -1 and low.find("smiley") != -1):
		GameState.unlock_achievement("mystery_leonidas_smiley")
		return "*bursts out laughing* Me?! Reverend Leonidas W. Smiley?! Do I look like a young minister of the Gospel to you, stranger? Ain't no Leonidas ever lived in Angel's Camp—just plain Jim Smiley! Though I'll bet you two-and-a-half whoever sent you looking for him knew good and well you'd get cornered by Simon Wheeler over in the tavern!"

	if low.find("bet") != -1 or low.find("wager") != -1 or low.find("race") != -1:
		if low.find("nag") != -1 or low.find("mare") != -1 or low.find("horse") != -1 or low.find("bird") != -1 or low.find("fence") != -1 or low.find("straddle") != -1 or low.find("bug") != -1 or low.find("side") != -1:
			side_wagers_requested.emit()
			return "Ha! Now you're speaking my language! Any way that suits the other man suits me—step right up to the wagering board and pick your side!"

	if low.find("bet") != -1 or low.find("wager") != -1 or low.find("40") != -1 or low.find("forty") != -1 or low.find("challenge") != -1:
		return "*slaps forty dollars onto the wooden crate beside his lattice box* Ha! Now you're talking! My forty's right here on the barrelhead—set your own frog beside Dan'l Webster whenever you're ready! (Or click 'Side Wagers' if you want a $5 warm-up on my mare, the fence birds, or a straddle-bug.)"

	return ""

func _check_hiram_chat_purchase(user_text: String) -> String:
	var low := user_text.to_lower()
	var wants_buy := false
	for bw in ["buy", "purchase", "i'll take", "ill take", "give me", "sell me", "get some", "get a ", "need some", "want some", "want a "]:
		if low.find(bw) != -1:
			wants_buy = true
			break
	if not wants_buy:
		return ""

	var item_keywords := [
		{"id": "quail_shot", "keys": ["quail shot", "birdshot", "quail", "shot", "pellet", "lead"]},
		{"id": "teaspoon", "keys": ["teaspoon", "tea-spoon", "spoon"]},
		{"id": "gold_pan", "keys": ["gold pan", "pan"]},
		{"id": "cornmeal", "keys": ["cornmeal", "meal"]},
		{"id": "tobacco", "keys": ["tobacco", "plug"]},
		{"id": "candle", "keys": ["candle", "tallow"]},
		{"id": "compass", "keys": ["compass"]}
	]
	for entry in item_keywords:
		var item_id := String(entry["id"])
		var keys: Array = entry["keys"]
		for k in keys:
			if low.find(String(k)) != -1:
				var info: Dictionary = GameState.ITEMS[item_id]
				var price: int = int(info["price"])
				var item_name := String(info["name"])
				if GameState.buy_item(item_id):
					GameState.notification_posted.emit("Bought: " + item_name, "Added to your satchel.", false)
					return "*weighs it squarely on his brass scale and slides it across the counter* There you are—one %s for $%d, tucked right into your satchel! Need anything else, or click 'Browse Store' to look over the rest of my shelves." % [item_name, price]
				return "That %s runs $%d, friend, and your pocket's a bit light right now (you've got $%d). Click 'Browse Store' if you'd like to sell back any unused goods at full price." % [item_name, price, GameState.money]
	return ""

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

func _is_broad_ask_for_more(user_text: String) -> bool:
	var low := user_text.to_lower()
	for phrase in ["tell me more", "what else", "anything else", "more", "clue", "clues", "gossip", "rumor", "news", "secret", "secrets", "help", "hint", "what's going on", "whats going on", "what is happening", "around town", "who else", "hello", "hi", "howdy"]:
		if low.find(phrase) != -1:
			return true
	return false

func _compose_local_reply(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> String:
	if not used_chunks_by_npc.has(npc_id):
		used_chunks_by_npc[npc_id] = {}
	var used: Dictionary = used_chunks_by_npc[npc_id]

	# 1. If a progressive Twain chunk was explicitly chosen, use it!
	if not forced_id.is_empty():
		var fc := _find_chunk_by_id(forced_id)
		var resps: Dictionary = fc.get("responses", {})
		if resps.has(npc_id):
			used[forced_id] = true
			return String(resps[npc_id])

	# 2. If user asked a general "tell me more / any clues / what else?" question, rotate fresh useful lore!
	if _is_broad_ask_for_more(user_text) and (retrieved.is_empty() or float(retrieved[0]["score"]) < 4.2):
		return _next_rotating_lore(npc_id)

	# 3. Prefer a strong retrieved chunk that this NPC hasn't already spoken!
	for item in retrieved:
		var c: Dictionary = item["chunk"]
		var cid := String(c.get("id", ""))
		var resps: Dictionary = c.get("responses", {})
		if resps.has(npc_id) and not used.has(cid):
			used[cid] = true
			return String(resps[npc_id])

	# 4. If user specifically re-asked about a chunk they already heard (high match score), answer it again OR share fresh lore!
	if retrieved.size() > 0 and float(retrieved[0]["score"]) >= 4.5:
		var c0: Dictionary = retrieved[0]["chunk"]
		var resps0: Dictionary = c0.get("responses", {})
		if resps0.has(npc_id):
			return String(resps0[npc_id])

	# 5. Otherwise, rotate through this NPC's rich deck of camp gossip, landmarks, and subtle clues—NEVER repeating the same generic sentence!
	return _next_rotating_lore(npc_id)

func _build_llm_prompt(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> Dictionary:
	var persona: Dictionary = NPC_PERSONAS.get(npc_id, {"name": npc_id, "role": "Townsperson", "voice": "1850s Gold Rush local"})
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

	var system_prompt := (
		"You are roleplaying as %s (%s) in 1850 Gold-Rush Angel's Camp, Calaveras County, California, inside an educational game based on Mark Twain's 'The Celebrated Jumping Frog of Calaveras County'.\n"
		+ "Voice & style: %s\n"
		+ "CRITICAL GAMEPLAY RULES:\n"
		+ "1. Stay strictly in character, be genuinely helpful and conversational (2 to 4 sentences), and never repeat yourself.\n"
		+ "2. Ground your facts ONLY in the retrieved context below.\n"
		+ "3. NEVER give away the unprompted story puzzle! Do NOT tell the student to ask Smiley for a frog, and do NOT tell them to feed quail shot to Dan'l Webster.\n"
		+ "4. You MAY share atmospheric camp gossip about the quiet white-suited stranger in Angel's Tavern, the shaded frog pond east across Angels Creek, Simon Wheeler, and Jim Smiley's animals.\n\n"
		+ "RETRIEVED KNOWLEDGE CONTEXT:\n%s"
	) % [String(persona["name"]), String(persona["role"]), String(persona["voice"]), context_block]

	var history: Array = conversation_history.get(npc_id, [])
	var recent_slice: Array = history.slice(maxi(0, history.size() - 6), history.size())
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

func _call_gemini(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> void:
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		_http.cancel_request()
	var prompt_data := _build_llm_prompt(npc_id, user_text, retrieved, forced_id)
	var contents: Array = []
	for msg in prompt_data["recent"]:
		contents.append({
			"role": "user" if msg["role"] == "user" else "model",
			"parts": [{"text": msg["text"]}]
		})
	var payload := {
		"system_instruction": {
			"parts": [{"text": prompt_data["system"]}]
		},
		"contents": contents,
		"generationConfig": {
			"temperature": 0.7,
			"maxOutputTokens": 220
		}
	}
	var url := "https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s" % [
		GameState.gemini_model,
		GameState.gemini_api_key.strip_edges()
	]
	_pending_request = {
		"provider": "gemini",
		"npc_id": npc_id,
		"user_text": user_text,
		"retrieved": retrieved,
		"forced_id": forced_id
	}
	var err := _http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		_fallback_to_local("Gemini request failed — using Local RAG")

func _on_http_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _pending_request.is_empty():
		return
	var req := _pending_request
	_pending_request = {}

	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		_fallback_to_local("%s offline (HTTP %d) — Local RAG" % [String(req["provider"]).capitalize(), response_code], req)
		return

	var text_body := body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(text_body)
	if not (parsed is Dictionary):
		_fallback_to_local("Invalid LLM JSON — Local RAG", req)
		return

	var reply_text := ""
	if req["provider"] == "ollama":
		var msg: Variant = parsed.get("message", {})
		if msg is Dictionary:
			reply_text = String(msg.get("content", "")).strip_edges()
	elif req["provider"] == "gemini":
		var cands: Variant = parsed.get("candidates", [])
		if cands is Array and cands.size() > 0:
			var content: Variant = cands[0].get("content", {})
			if content is Dictionary:
				var parts: Variant = content.get("parts", [])
				if parts is Array and parts.size() > 0:
					reply_text = String(parts[0].get("text", "")).strip_edges()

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
