extends Node
class_name RAGEngine

signal response_ready(npc_id: String, reply_text: String, retrieved_chunks: Array, mode_used: String)
signal smiley_sent_for_frog()
signal contest_requested()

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
	"horse": ["mare", "nag", "asthma"],
	"pup": ["andrew", "jackson", "dog", "bull"],
	"dog": ["andrew", "jackson", "pup", "bull"],
	"minister": ["leonidas", "reverend", "parson"],
	"preacher": ["parson", "walker", "camp"],
	"rev": ["leonidas", "reverend"],
	"wager": ["bet", "betting", "forty", "gamble"],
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
	"swamp": ["pond", "frog", "pines", "aspen"]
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
		"voice": "Warm, gruff Gold Rush bartender who pours sarsaparilla, gossips about camp locals, and points travelers toward sights around town without spoiling puzzles.",
		"greeting": "Name your poison, traveler—coffee, sarsaparilla, or cider. Pull up a stool. You'll find old Simon Wheeler dozing by the stove, Miner Jed at the cards, and a quiet feller in a white suit nursing his pipe in the back corner."
	},
	"hiram": {
		"name": "Hiram Briggs",
		"role": "Proprietor of Calaveras General Store & Assayer",
		"voice": "Practical, polite 1850s storekeeper proud of his stock of mining and camp supplies. Treats all store items equally without hinting at any puzzle.",
		"greeting": "Step right in, friend! Calaveras General Store & Assayer—finest supplies between Sonora and Mokelumne Hill. Browse the counter or ask me if you're after anything particular."
	},
	"parson": {
		"name": "Parson Walker",
		"role": "Earnest camp-meeting preacher south of Main Street",
		"voice": "Kind, dignified, slightly weary frontier preacher grateful for his wife's recovery and bemused by Jim Smiley's betting mania.",
		"greeting": "Good day to you, traveler, and welcome to our camp-meeting ground. Peace be upon your journey through this boisterous mining camp."
	},
	"pete": {
		"name": "Sluice-Box Pete",
		"role": "Grizzled '49er prospector panning beside the unfinished Big Flume on Angels Creek",
		"voice": "Salty, philosophical frontier miner who knows the history of the '49 rush, the unfinished flume, and the quiet frog pond across the creek.",
		"greeting": "Watch your boots on the wet stones, friend! Water's cold coming down from the Sierra snowpack. Look up at that half-built Big Flume—half this camp's chasing fool's gold while the smart ones watch the show."
	},
	"jed": {
		"name": "Miner Jed",
		"role": "Card-playing prospector in Angel's Tavern",
		"voice": "Boisterous, friendly Gold Rush miner who has lost plenty of bets to Jim Smiley.",
		"greeting": "Ha! Fresh face in Angel's Camp! Keep a tight grip on your poke of gold dust—between the card tables and Jim Smiley outside with that box of his, a feller's pockets lighten up mighty quick."
	}
}

var chunks: Array = []
var doc_tokens: Array = []
var doc_freqs: Dictionary = {}
var avg_doc_len: float = 1.0
var conversation_history: Dictionary = {} # npc_id -> Array of {role, text}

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
	# Normalize apostrophes like Dan'l -> danl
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
	avg_doc_len = max(1.0, float(total_len) / max(1.0, float(chunks.size())))

func retrieve(query: String, npc_id: String, top_k: int = 3) -> Array:
	var q_tokens := _tokenize(query, true)
	var q_lower := query.to_lower()
	var n_docs := float(max(1, chunks.size()))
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

		# Exact phrase boost on chunk tags
		var tags: Array = c.get("tags", [])
		for tag in tags:
			var tl := String(tag).to_lower()
			if tl.length() >= 3 and q_lower.find(tl) != -1:
				bm25 += 2.8

		# Speaker affinity weighting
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
	for i in range(min(top_k, scored.size())):
		if scored[i]["score"] > 0.15:
			results.append(scored[i])
	return results

func get_greeting(npc_id: String) -> String:
	if npc_id == "smiley":
		if GameState.contest_state == GameState.CONTEST_FETCHING:
			return "Hold on now—I'm off to the swamp to catch you a frog! Mind my lattice box!"
		elif GameState.contest_state == GameState.CONTEST_READY:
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

	# 1. Check critical deterministic story interactions (Jim Smiley wager/frog request & contest start)
	if npc_id == "smiley":
		var smiley_event := _check_smiley_gameplay_triggers(trimmed)
		if not smiley_event.is_empty():
			var retrieved_ev := retrieve(trimmed, npc_id, 3)
			conversation_history[npc_id].append({"role": "npc", "text": smiley_event})
			response_ready.emit(npc_id, smiley_event, retrieved_ev, "Story Event")
			return

	# 2. Retrieve relevant RAG chunks from knowledge_base.json
	var retrieved := retrieve(trimmed, npc_id, 3)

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

	# If Smiley is already back with the swamp frog, check if player says ready/jump/race/start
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

	# CONTEST_IDLE: Student MUST figure out to ask Smiley for a frog / state they don't have a frog!
	var mentions_frog := low.find("frog") != -1
	var asks_for_frog := false
	if mentions_frog:
		var patterns := [
			"no frog", "dont have", "don't have", "aint got", "ain't got",
			"havent got", "haven't got", "need a frog", "need one", "get me",
			"catch me", "fetch me", "find me", "bring me", "had a frog",
			"have a frog", "without a frog", "got a frog", "give me a",
			"lend me", "borrow", "for me", "spare frog", "second frog",
			"another frog", "get a frog", "catch a frog", "where can i get"
		]
		for p in patterns:
			if low.find(p) != -1:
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

	# If player asks what's in the box (classic Twain line!)
	if low.find("box") != -1 or low.find("what") != -1 and (low.find("got") != -1 or low.find("inside") != -1 or low.find("carrying") != -1):
		return "*sorter indifferent like* It might be a parrot, or it might be a canary, maybe—but it ain't; it's only just a frog. Good enough for one thing, though: I'll risk forty dollars he can outjump any frog in Calaveras County."

	# If player says "don't see no points" / "looks like any other frog"
	if low.find("point") != -1 or low.find("p'int") != -1 or low.find("any other frog") != -1 or low.find("better") != -1 or low.find("ordinary") != -1:
		return "Maybe you don't see no p'ints about him, and maybe you do! Maybe you understand frogs, and maybe you ain't only an amateur, as it were. Anyways, I've got my opinion, and I'll risk forty dollars he can outjump any frog in Calaveras County."

	# If player tries to bet directly without asking for a frog
	if low.find("bet") != -1 or low.find("wager") != -1 or low.find("40") != -1 or low.find("forty") != -1 or low.find("challenge") != -1:
		return "Ha! Now you're talking! I'll put up forty dollars right now that Dan'l Webster here can outjump any frog in Calaveras County. Course, it takes two frogs to hold a proper jumping match..."

	return ""

func _select_progressive_twain_chunk(user_text: String, retrieved: Array) -> String:
	var low := user_text.to_lower()

	# Direct topic checks first
	if low.find("huck") != -1 or low.find("finn") != -1 or low.find("raft") != -1 or low.find("sivilization") != -1 or low.find("hemingway") != -1:
		return "bio_huckleberry_finn"
	if low.find("tom") != -1 or low.find("sawyer") != -1 or low.find("whitewash") != -1 or low.find("fence") != -1:
		return "bio_tom_sawyer"
	if low.find("virginia") != -1 or low.find("nevada") != -1 or low.find("journal") != -1 or low.find("newspaper") != -1 or low.find("reporter") != -1 or low.find("enterprise") != -1 or low.find("silver") != -1 or low.find("duel") != -1:
		return "bio_virginia_city_journalist"
	if low.find("mississippi") != -1 or low.find("childhood") != -1 or low.find("boyhood") != -1 or low.find("hannibal") != -1 or low.find("missouri") != -1 or low.find("river") != -1 or low.find("steamboat") != -1 or low.find("pilot") != -1 or low.find("fathom") != -1 or low.find("clemens") != -1 or low.find("samuel") != -1 or low.find("pen name") != -1 or low.find("mark twain") != -1:
		return "bio_mississippi_childhood"

	# Progressive disclosure for broad questions about his works/books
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

	# Progressive disclosure for broad questions about his life/background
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

	# Unlock from forced Twain chunk
	if not forced_id.is_empty():
		var fc := _find_chunk_by_id(forced_id)
		if not fc.is_empty():
			for u in fc.get("unlocks", []):
				GameState.unlock_achievement(String(u))

	# Unlock from high-confidence retrieved chunks
	if retrieved.size() > 0 and float(retrieved[0]["score"]) >= 2.2:
		var top_chunk: Dictionary = retrieved[0]["chunk"]
		var speakers: Array = top_chunk.get("speakers", [])
		if speakers.has(npc_id) or float(retrieved[0]["score"]) >= 4.0:
			for u in top_chunk.get("unlocks", []):
				var u_str := String(u)
				# Guard Twain Easter egg points so they ONLY trigger when talking to Twain!
				if u_str.begins_with("twain_") and npc_id != "twain":
					continue
				GameState.unlock_achievement(u_str)

	# Extra direct phrase checks for literary knowledge
	if npc_id == "wheeler" and (low.find("leonidas") != -1 or low.find("reverend") != -1 or low.find("minister") != -1):
		GameState.unlock_achievement("know_leonidas")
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

func _compose_local_reply(npc_id: String, user_text: String, retrieved: Array, forced_id: String) -> String:
	# 1. If a progressive Twain chunk was chosen, use it directly
	if not forced_id.is_empty():
		var fc := _find_chunk_by_id(forced_id)
		var resps: Dictionary = fc.get("responses", {})
		if resps.has(npc_id):
			return String(resps[npc_id])

	# 2. Check top retrieved chunks for an in-character response
	for item in retrieved:
		var c: Dictionary = item["chunk"]
		var resps: Dictionary = c.get("responses", {})
		if resps.has(npc_id):
			return String(resps[npc_id])

	# 3. If retrieved chunk exists for another speaker, weave a grounded in-character paraphrase
	if retrieved.size() > 0:
		var top: Dictionary = retrieved[0]["chunk"]
		var title := String(top.get("title", ""))
		match npc_id:
			"twain":
				return "*puffs his corncob pipe thoughtfully* Interesting you bring up %s. Out here in the mining camps, every tall tale carries a grain of truth about human vanity—ask me about my river days, my newspaper work out West, or the books I've got brewing if you're curious." % title.to_lower()
			"wheeler":
				return "Now that reminds me—I don't know much about %s, stranger, but there was a feller here once named Jim Smiley who'd bet on anything from a horse-race to a straddle-bug, and he had a bull-pup named Andrew Jackson and a frog named Dan'l Webster..." % title.to_lower()
			"smiley":
				return "I ain't much for long talk about %s, stranger—I'm a man of action and fair wagers! Now take a look at my little lattice box here if you've got forty dollars and nerve!" % title.to_lower()
			"hiram":
				return "Can't say I know the whole story on %s, friend—I keep my head in the ledger. Need anything from the General Store shelves? Gold pans, cornmeal, teaspoons, quail shot, tobacco, candles, or a compass?" % title.to_lower()

	# 4. Conversational fallbacks in character (never giving away puzzle answers!)
	var low := user_text.to_lower()
	if low.find("hello") != -1 or low.find("hi") != -1 or low.find("howdy") != -1 or low.find("good day") != -1:
		return get_greeting(npc_id)

	match npc_id:
		"twain":
			return "*watches a curl of smoke drift from his corncob pipe* A quiet drink in a dusty saloon is a fine place to study folks. Ask me about where I grew up, what brought me out West, the tales I've written, or why American speech beats stiff British prose any day."
		"wheeler":
			return "*blinks gently by the warm bar-room stove without cracking a smile* Well now, stranger, did a friend of yours back East send you to inquire after somebody? Or maybe you'd care to hear about Jim Smiley, his fifteen-minute nag, his bull-pup Andrew Jackson, or his educated frog Dan'l Webster?"
		"smiley":
			return "*jingles coins in his waistcoat pocket* I've got Dan'l Webster right here in my lattice box, stranger. Best jumper in Calaveras County—forty dollars says no frog can beat him! What do you think of him?"
		"gus":
			return "*wipes a glass with his apron* Pouring drinks and listening to miners brag is my whole trade. Try chatting with old Simon Wheeler by the stove—or that sharp-eyed stranger in the white suit over in the corner booth."
		"hiram":
			return "Everything's priced fair and square on the counter! Click 'Browse Store' anytime—or ask me about anything on the shelves."
		"parson":
			return "My wife and I give thanks every morning for the Lord's mercy. Even Brother Smiley shows up regular at our camp-meetings—though I do wish he'd stop laying odds during the sermon."
		"pete":
			return "*swirls gravel in his tin pan* Nothing but iron pyrites in this scoop! Stick around Angel's Camp long enough and you'll see the whole Gilded Age in miniature. Follow the trail across the bridge if you want a cool spot beneath the pines and aspens."
		"jed":
			return "If you're heading out on Main Street, watch out for Jim Smiley. That man's got a bull-pup story, a wheezing mare in the corral, and a frog in a lattice box he swears is worth forty dollars!"
		_:
			return "Fine weather in Calaveras County today, stranger."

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
		+ "1. Stay strictly in character and keep replies concise (2 to 4 sentences).\n"
		+ "2. Ground your facts ONLY in the retrieved context below.\n"
		+ "3. NEVER give the student puzzle hints! Do NOT tell them to ask Smiley for a frog, do NOT tell them to buy or feed quail shot to Dan'l Webster, and do NOT break the fourth wall.\n"
		+ "4. If you are the Stranger in White (Mark Twain), only share details about the Mississippi River, Virginia City journalism, Tom Sawyer, or Huckleberry Finn when naturally relevant to what the player asked.\n\n"
		+ "RETRIEVED KNOWLEDGE CONTEXT:\n%s"
	) % [String(persona["name"]), String(persona["role"]), String(persona["voice"]), context_block]

	var history: Array = conversation_history.get(npc_id, [])
	var recent_slice: Array = history.slice(max(0, history.size() - 6), history.size())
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
	# Also scan LLM reply for Twain Easter egg keywords so natural AI answers award points!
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
