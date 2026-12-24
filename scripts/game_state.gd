extends Node

signal score_changed(new_score: int, delta: int, reason: String)
signal money_changed(new_money: int)
signal inventory_changed()
signal location_changed(loc_id: String, loc_name: String)
signal contest_state_changed(new_state: String)
signal notification_posted(title: String, body: String, is_points: bool)
signal twain_revealed()

const CONTEST_IDLE := "idle"
const CONTEST_FETCHING := "fetching_frog"
const CONTEST_READY := "ready_for_contest"
const CONTEST_WON := "won"
const CONTEST_LOST := "lost"

var score: int = 0
var money: int = 50
var current_location_id: String = "main_street"
var current_location_name: String = "Main Street — Angel's Camp"

var contest_state: String = CONTEST_IDLE
var danl_fed_quail_shot: bool = false
var used_teaspoon_bonus: bool = false
var wager_on_table: int = 0
var smiley_return_timer: float = 0.0
var twain_identity_known: bool = false

# Inventory: item_id -> count
var inventory: Dictionary = {
	"pocket_watch": 1
}

# Store catalog (ordinary Gold Rush goods; Quail Shot is not highlighted or flagged)
const ITEMS: Dictionary = {
	"pocket_watch": {
		"name": "Brass Pocket Watch",
		"desc": "A well-worn timepiece from back East. Keeps steady time even in Calaveras dust.",
		"price": 0,
		"sellable": false
	},
	"gold_pan": {
		"name": "Tin Gold Pan",
		"desc": "A wide flared iron-tin pan for washing paydirt down by Angels Creek.",
		"price": 4,
		"sellable": true
	},
	"teaspoon": {
		"name": "Tin Teaspoon",
		"desc": "A small stamped-tin spoon found on the bar at Angel's Tavern—handy for measuring fine things.",
		"price": 0,
		"sellable": false
	},
	"quail_shot": {
		"name": "Pouch of Quail Shot",
		"desc": "A heavy little canvas pouch packed with fine lead birdshot for hunting mountain quail.",
		"price": 2,
		"sellable": true
	},
	"tobacco": {
		"name": "Plug of Tobacco",
		"desc": "Dark cured Virginia leaf popular among miners and riverboat men.",
		"price": 2,
		"sellable": true
	},
	"cornmeal": {
		"name": "Bag of Cornmeal",
		"desc": "Coarse yellow meal for baking skillet johnnycakes over a camp stove.",
		"price": 3,
		"sellable": true
	},
	"candle": {
		"name": "Tallow Candle",
		"desc": "A thick hand-dipped tallow candle for lighting dark cabin corners.",
		"price": 1,
		"sellable": true
	},
	"compass": {
		"name": "Pocket Compass",
		"desc": "A brass needle compass for keeping your bearings in the Sierra foothills.",
		"price": 5,
		"sellable": true
	},
	"dog_homage": {
		"name": "Hand-Written Homage to Andrew Jackson",
		"desc": "A heartfelt eulogy scribbled in rough pencil on brown camp paper by Sluice-Box Pete honoring Jim Smiley's brave little bull-pup—ready to post on Andrew Jackson's doghouse.",
		"price": 0,
		"sellable": false
	},
	"straddle_bug": {
		"name": "Sleeping Straddle-Bug",
		"desc": "Jim Smiley's missing straddle-bug, found curled up fast asleep inside the covered wagon—worth a $5 reward if returned safe and sound!",
		"price": 0,
		"sellable": false
	}
}

# Achievement / Scoring registry (hidden until unlocked so students are never prompted!)
const ACHIEVEMENTS: Dictionary = {
	# Core Story Puzzle (Unprompted)
	"story_ask_frog": {"points": 100, "category": "The Wager", "label": "Got Jim Smiley to go catch you a frog for the $40 bet"},
	"story_feed_shot": {"points": 200, "category": "The Wager", "label": "Filled Dan'l Webster with quail shot while Smiley was at the swamp"},
	"story_teaspoon": {"points": 50, "category": "The Wager", "label": "Used a proper teaspoon just as in Mark Twain's story"},
	"story_win_contest": {"points": 300, "category": "The Wager", "label": "Won the Calaveras County Jumping Frog Contest"},

	# Side-Quests: Wagering Against Jim Smiley
	"wager_nag_won": {"points": 100, "category": "Side Wagers", "label": "Won a $5 chance wager against Smiley on the Fifteen-Minute Nag race"},
	"wager_bug_won": {"points": 100, "category": "Side Wagers", "label": "Won a $5 chance wager against Smiley on the Straddle-Bug expedition"},
	"wager_birds_played": {"points": 75, "category": "Side Wagers", "label": "Took Jim Smiley up on his famous 'Two Birds on a Fence' wager"},

	# Side-Mystery: Where Did Rev. Leonidas W. Smiley Go?
	"mystery_leonidas_parson": {"points": 75, "category": "The Leonidas Mystery", "label": "Checked Parson Walker's circuit-preacher register for Rev. Leonidas W. Smiley"},
	"mystery_leonidas_ledger": {"points": 75, "category": "The Leonidas Mystery", "label": "Found the unclaimed letter to Rev. L. W. Smiley in Hiram's General Store"},
	"mystery_leonidas_smiley": {"points": 75, "category": "The Leonidas Mystery", "label": "Confronted Jim Smiley about whether he is Rev. Leonidas W. Smiley"},
	"mystery_leonidas_solved": {"points": 150, "category": "The Leonidas Mystery", "label": "Solved the Leonidas W. Smiley mystery: an Eastern hoax to trap you with Simon Wheeler"},

	# Side-Quest: Homage to Andrew Jackson
	"quest_dog_homage_posted": {"points": 100, "category": "Camp Side-Quests", "label": "Posted Sluice-Box Pete's hand-written homage on Andrew Jackson's doghouse"},
	"quest_dog_homage_complete": {"points": 150, "category": "Camp Side-Quests", "label": "Returned to Sluice-Box Pete by the Big Flume and learned the secret of the hidden cabin in the pines"},
	"egg_found_bug": {"points": 75, "category": "Camp Side-Quests", "label": "Found Jim Smiley's lost straddle-bug curled up asleep inside the covered wagon"},
	"egg_returned_bug": {"points": 125, "category": "Camp Side-Quests", "label": "Returned the lost straddle-bug safely to Jim Smiley and collected the $5 reward"},

	# Mark Twain Easter Egg (4 required triggers + completion bonus)
	"twain_mississippi": {"points": 150, "category": "The Stranger in White", "label": "Uncovered the Stranger's childhood along the Mississippi River"},
	"twain_virginia_city": {"points": 150, "category": "The Stranger in White", "label": "Uncovered his work as a journalist in Virginia City"},
	"twain_tom_sawyer": {"points": 150, "category": "The Stranger in White", "label": "Got the Stranger to mention The Adventures of Tom Sawyer"},
	"twain_huck_finn": {"points": 150, "category": "The Stranger in White", "label": "Got the Stranger to mention Adventures of Huckleberry Finn"},
	"twain_all_four": {"points": 100, "category": "The Stranger in White", "label": "Master Interviewer: Uncovered all four Mark Twain milestones"},

	# Exploration
	"loc_frog_pond": {"points": 200, "category": "Exploration", "label": "Found the Frog Pond at the edge of town beneath the pines and aspens"},
	"pond_first_catch": {"points": 75, "category": "Exploration", "label": "Scooped your first sluggish mud-frog out of the Frog Pond"},
	"pond_master_catcher": {"points": 150, "category": "Exploration", "label": "Cleared all the sluggish frogs from the pond, leaving only the Champion Jumper for Smiley to catch"},
	"loc_all_camp": {"points": 100, "category": "Exploration", "label": "Explored every landmark of Gold-Rush Angel's Camp"},

	# Literary & Story Knowledge (RAG Conversations)
	"know_leonidas": {"points": 100, "category": "Literary Knowledge", "label": "Asked Simon Wheeler about Rev. Leonidas W. Smiley"},
	"know_smiley_bets": {"points": 50, "category": "Literary Knowledge", "label": "Discussed Jim Smiley's compulsion to bet on anything"},
	"know_parson_wife": {"points": 75, "category": "Literary Knowledge", "label": "Recalled Smiley's two-and-a-half bet on Parson Walker's sick wife"},
	"know_nag": {"points": 75, "category": "Literary Knowledge", "label": "Recalled Smiley's asthmatic 'fifteen-minute nag'"},
	"know_andrew_jackson": {"points": 75, "category": "Literary Knowledge", "label": "Recalled Andrew Jackson the bull-pup and his tragic final fight"},
	"know_danl_webster": {"points": 75, "category": "Literary Knowledge", "label": "Discussed Dan'l Webster's education and political namesake"},
	"know_yellow_cow": {"points": 50, "category": "Literary Knowledge", "label": "Heard Simon Wheeler's yarn about the yeller one-eyed cow"},
	"know_smiley_cat": {"points": 75, "category": "Literary Knowledge", "label": "Asked Jim Smiley about his sly striped tom-cat perched outside Angel's Tavern"},
	"know_pen_name": {"points": 75, "category": "Literary Knowledge", "label": "Discussed Samuel Clemens and the 'two fathoms' meaning of Mark Twain"},
	"know_gilded_satire": {"points": 75, "category": "Literary Knowledge", "label": "Discussed 'The Gilded Age' and Twain's biting social satire"},
	"know_vernacular_frame": {"points": 100, "category": "Literary Knowledge", "label": "Discussed vernacular dialect, deadpan delivery, and frame narrative power"},
	"know_archetypes": {"points": 75, "category": "Literary Knowledge", "label": "Identified Twain's Four American Archetypes"},
	"know_moral_lineage": {"points": 100, "category": "Literary Knowledge", "label": "Connected Twain to Irving, Franklin, Apess, Douglass, and 'sivilization'"}
}

var unlocked_achievements: Dictionary = {}
var discovered_locations: Dictionary = {"main_street": true}
var picked_bar_teaspoon: bool = false
var dog_homage_quest_state: String = "not_started" # "not_started", "carrying", "posted", "complete"
var bug_quest_state: String = "lost" # "lost", "carrying", "returned"
var side_wagers_won: Dictionary = {} # "nag", "bug", "birds"
var pond_cleared_for_champion: bool = false
var best_frog_catch: int = 0
var total_frogs_caught: int = 0
var student_name: String = ""
var dialogue_log: Array = [] # Array of {npc, asked, replied}
var characters_spoken_with: Dictionary = {}

# Hybrid RAG & App Settings (persisted locally to user://settings.cfg)
# Set DEFAULT_PROXY_URL once your Cloudflare Worker is deployed so all students get live AI automatically!
const SETTINGS_VERSION := 2
const DEFAULT_PROXY_URL := "https://angels-camp-ai.mkassorla.workers.dev"
var rag_mode: String = "proxy" if not DEFAULT_PROXY_URL.is_empty() else "local" # "proxy", "local", "ollama", "gemini"
var proxy_url: String = DEFAULT_PROXY_URL
var user_overrode_mode: bool = false
var ollama_url: String = "http://localhost:11434/api/chat"
var ollama_model: String = "llama3.2"
var gemini_api_key: String = ""
var gemini_model: String = "gemini-3.5-flash-lite"
var show_rag_inspector: bool = false
var audio_muted: bool = false

func _ready() -> void:
	load_settings()

func unlock_achievement(key: String) -> bool:
	if not ACHIEVEMENTS.has(key):
		return false
	if unlocked_achievements.has(key):
		return false
	unlocked_achievements[key] = true
	var info: Dictionary = ACHIEVEMENTS[key]
	var pts: int = int(info["points"])
	score += pts
	score_changed.emit(score, pts, String(info["label"]))
	notification_posted.emit("+%d Points!" % pts, String(info["label"]), true)

	# Reveal Mark Twain's identity subtly once any of his 4 bio milestones or pen name is uncovered
	if key in ["twain_mississippi", "twain_virginia_city", "twain_tom_sawyer", "twain_huck_finn", "know_pen_name"]:
		if not twain_identity_known:
			twain_identity_known = true
			twain_revealed.emit()

	# Check completion bonus for all 4 Twain milestones
	if key in ["twain_mississippi", "twain_virginia_city", "twain_tom_sawyer", "twain_huck_finn"]:
		if unlocked_achievements.has("twain_mississippi") \
		and unlocked_achievements.has("twain_virginia_city") \
		and unlocked_achievements.has("twain_tom_sawyer") \
		and unlocked_achievements.has("twain_huck_finn"):
			unlock_achievement("twain_all_four")

	return true

func set_location(loc_id: String, loc_name: String) -> void:
	if current_location_id != loc_id:
		current_location_id = loc_id
		current_location_name = loc_name
		location_changed.emit(loc_id, loc_name)
	if not discovered_locations.has(loc_id):
		discovered_locations[loc_id] = true
		if loc_id == "frog_pond":
			unlock_achievement("loc_frog_pond")
		else:
			notification_posted.emit("Discovered: " + loc_name, "Added to your Angel's Camp journal.", false)
		# Check if all 5 major landmarks discovered
		var required := ["tavern", "general_store", "big_flume", "corral_camp", "frog_pond"]
		var all_found := true
		for r in required:
			if not discovered_locations.has(r):
				all_found = false
				break
		if all_found:
			unlock_achievement("loc_all_camp")

func add_item(item_id: String, qty: int = 1) -> void:
	if not ITEMS.has(item_id):
		return
	inventory[item_id] = int(inventory.get(item_id, 0)) + qty
	inventory_changed.emit()

func remove_item(item_id: String, qty: int = 1) -> bool:
	var cur: int = int(inventory.get(item_id, 0))
	if cur < qty:
		return false
	cur -= qty
	if cur <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = cur
	inventory_changed.emit()
	return true

func has_item(item_id: String) -> bool:
	return int(inventory.get(item_id, 0)) > 0

func buy_item(item_id: String) -> bool:
	if not ITEMS.has(item_id):
		return false
	var price: int = int(ITEMS[item_id]["price"])
	if money < price:
		return false
	money -= price
	add_item(item_id, 1)
	money_changed.emit(money)
	return true

func sell_item(item_id: String) -> bool:
	if not ITEMS.has(item_id) or not bool(ITEMS[item_id].get("sellable", false)):
		return false
	if not remove_item(item_id, 1):
		return false
	var price: int = int(ITEMS[item_id]["price"])
	money += price
	money_changed.emit(money)
	return true

func adjust_money(delta: int) -> void:
	money += delta
	money_changed.emit(money)

func set_contest_state(new_state: String) -> void:
	contest_state = new_state
	contest_state_changed.emit(new_state)

func feed_danl_quail_shot() -> bool:
	if not has_item("quail_shot") or not has_item("teaspoon"):
		return false
	if danl_fed_quail_shot:
		return false
	remove_item("quail_shot", 1)
	danl_fed_quail_shot = true
	used_teaspoon_bonus = true
	unlock_achievement("story_feed_shot")
	unlock_achievement("story_teaspoon")
	return true

func reset_wager_for_retry() -> void:
	contest_state = CONTEST_IDLE
	danl_fed_quail_shot = false
	wager_on_table = 0
	if money < 42:
		money = 50
		money_changed.emit(money)
	contest_state_changed.emit(contest_state)

func get_max_possible_score() -> int:
	var total := 0
	for k in ACHIEVEMENTS.keys():
		total += int(ACHIEVEMENTS[k]["points"])
	return total

func get_cash_bonus() -> int:
	return maxi(0, money)

func get_final_score() -> int:
	return score + get_cash_bonus()

func get_literary_rank() -> String:
	var final_pts := get_final_score()
	if final_pts >= 2900:
		return "Mark Twain's Chosen Chronicler"
	if final_pts >= 2200:
		return "Master of the Vernacular"
	if final_pts >= 1500:
		return "Sharp-Eyed Frontier Raconteur"
	if final_pts >= 800:
		return "Calaveras Camp Regular"
	return "Eastern Tenderfoot"

func record_dialogue(npc_name: String, asked: String, replied: String) -> void:
	characters_spoken_with[npc_name] = true
	dialogue_log.append({
		"npc": npc_name,
		"asked": asked,
		"replied": replied
	})
	if dialogue_log.size() > 60:
		dialogue_log.remove_at(0)

func build_journal_report(p_student_name: String = "") -> String:
	var clean_name := p_student_name.strip_edges()
	if clean_name.is_empty():
		clean_name = student_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "(Name not entered)"
	else:
		student_name = clean_name

	var max_pts := get_max_possible_score()
	var cash_bonus := get_cash_bonus()
	var final_pts := get_final_score()
	var dt_str := Time.get_datetime_string_from_system(false, true)
	var contest_label := "Not Completed Yet"
	match contest_state:
		CONTEST_WON: contest_label = "WON ($40 Wager Against Jim Smiley & Dan'l Webster)"
		CONTEST_LOST: contest_label = "Attempted (Dan'l Webster won)"
		CONTEST_FETCHING: contest_label = "In Progress (Smiley fetching frog)"
		CONTEST_READY: contest_label = "Ready to Race"

	# Deterministic receipt code from student name + final score + unlocked count + contest state
	var sig_src := "%s|%d|%d|%d|%s|%d" % [clean_name.to_lower(), score, cash_bonus, unlocked_achievements.size(), contest_state, dialogue_log.size()]
	var h: int = int(sig_src.hash()) & 0x7FFFFFFF
	var receipt := "AC-%04X-%04X" % [(h >> 16) & 0xFFFF, h & 0xFFFF]

	var lines: Array = []
	lines.append("======================================================================")
	lines.append("  ANGEL'S CAMP: THE CELEBRATED JUMPING FROG — STUDENT PLAY JOURNAL")
	lines.append("======================================================================")
	lines.append("Student Name:          %s" % clean_name)
	lines.append("Date & Time Exported:  %s" % dt_str)
	lines.append("Milestones Score:      %d / %d pts" % [score, max_pts])
	lines.append("Pocket Cash Bonus:     +$%d -> +%d pts (1 pt per dollar)" % [money, cash_bonus])
	lines.append("FINAL TOTAL SCORE:     %d pts" % final_pts)
	lines.append("Literary Rank:         %s" % get_literary_rank())
	lines.append("Jumping Frog Contest:  %s" % contest_label)
	lines.append("Landmarks Discovered:  %d / 6" % discovered_locations.size())
	lines.append("Milestones Earned:     %d / %d" % [unlocked_achievements.size(), ACHIEVEMENTS.size()])
	lines.append("Characters Spoken To:  %d (%d questions asked)" % [characters_spoken_with.size(), dialogue_log.size()])
	lines.append("Verification Code:     %s" % receipt)
	lines.append("")
	lines.append("----------------------------------------------------------------------")
	lines.append("  MILESTONES & POINTS EARNED")
	lines.append("----------------------------------------------------------------------")

	var categories := [
		"The Wager", "Side Wagers", "Camp Side-Quests",
		"The Leonidas Mystery", "The Stranger in White",
		"Exploration", "Literary Knowledge"
	]
	for cat in categories:
		lines.append("")
		lines.append("[ %s ]" % cat.to_upper())
		var found_any := false
		for key in ACHIEVEMENTS.keys():
			var info: Dictionary = ACHIEVEMENTS[key]
			if String(info["category"]) != cat:
				continue
			if unlocked_achievements.has(key):
				found_any = true
				lines.append("  [x] (+%d pts) %s" % [int(info["points"]), String(info["label"])])
		if not found_any:
			lines.append("  (None recorded)")

	lines.append("")
	lines.append("----------------------------------------------------------------------")
	lines.append("  CONVERSATION LOG (%d EXCHANGES)" % dialogue_log.size())
	lines.append("----------------------------------------------------------------------")
	if dialogue_log.is_empty():
		lines.append("  (No character conversations recorded yet.)")
	else:
		for i in range(dialogue_log.size()):
			var entry: Dictionary = dialogue_log[i]
			lines.append("%d. To %s: \"%s\"" % [i + 1, String(entry["npc"]), String(entry["asked"])])
			var rep_snip := String(entry["replied"]).replace("\n", " ")
			if rep_snip.length() > 220:
				rep_snip = rep_snip.left(217) + "..."
			lines.append("   %s: %s" % [String(entry["npc"]), rep_snip])

	lines.append("")
	lines.append("======================================================================")
	lines.append("Game URL: https://mkassorla.github.io/angels-camp-jumping-frog/")
	return "\n".join(lines) + "\n"

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("rag", "version", SETTINGS_VERSION)
	cfg.set_value("rag", "mode", rag_mode)
	cfg.set_value("rag", "proxy_url", proxy_url)
	cfg.set_value("rag", "user_overrode_mode", user_overrode_mode)
	cfg.set_value("rag", "ollama_url", ollama_url)
	cfg.set_value("rag", "ollama_model", ollama_model)
	cfg.set_value("rag", "gemini_api_key", gemini_api_key)
	cfg.set_value("rag", "gemini_model", gemini_model)
	cfg.set_value("rag", "show_inspector", show_rag_inspector)
	cfg.set_value("audio", "muted", audio_muted)
	cfg.save("user://settings.cfg")

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var default_mode := "proxy" if not DEFAULT_PROXY_URL.is_empty() else "local"
	if cfg.load("user://settings.cfg") == OK:
		var saved_ver: int = int(cfg.get_value("rag", "version", 1))
		user_overrode_mode = bool(cfg.get_value("rag", "user_overrode_mode", false))
		rag_mode = String(cfg.get_value("rag", "mode", default_mode))
		proxy_url = String(cfg.get_value("rag", "proxy_url", DEFAULT_PROXY_URL))
		if proxy_url.is_empty() and not DEFAULT_PROXY_URL.is_empty():
			proxy_url = DEFAULT_PROXY_URL
		# Automatically migrate pre-proxy saved settings to Class Cloudflare AI Proxy once!
		if saved_ver < SETTINGS_VERSION and not DEFAULT_PROXY_URL.is_empty():
			rag_mode = "proxy"
			proxy_url = DEFAULT_PROXY_URL
		ollama_url = String(cfg.get_value("rag", "ollama_url", "http://localhost:11434/api/chat"))
		ollama_model = String(cfg.get_value("rag", "ollama_model", "llama3.2"))
		gemini_api_key = String(cfg.get_value("rag", "gemini_api_key", ""))
		gemini_model = String(cfg.get_value("rag", "gemini_model", "gemini-3.5-flash-lite"))
		if saved_ver < SETTINGS_VERSION and gemini_model == "gemini-2.5-flash":
			gemini_model = "gemini-3.5-flash-lite"
		show_rag_inspector = bool(cfg.get_value("rag", "show_inspector", false))
		audio_muted = bool(cfg.get_value("audio", "muted", false))
	else:
		rag_mode = default_mode
		proxy_url = DEFAULT_PROXY_URL
