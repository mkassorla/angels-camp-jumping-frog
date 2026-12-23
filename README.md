# Angel's Camp: The Celebrated Jumping Frog

An interactive **3D** Gold-Rush literary exploration & RAG game built in **Godot 4.3+** (with instant **1st Person / 3rd Person / Town Overview** camera switching via **`V`** or the HUD button!) based on Mark Twain's *"The Celebrated Jumping Frog of Calaveras County"* and your American Literature course notes.

Students explore 1850 **Angel's Camp, Calaveras County**, converse freely with townsfolk via a **Hybrid RAG engine** (100% free & offline by default, with optional Ollama or Gemini API support), and must draw on their actual knowledge of the reading—**with zero hints or prompts**—to outwit Jim Smiley and uncover hidden literary Easter eggs.

---

## Hosting Online & Sharing a Link with Students (Free on GitHub Pages)

This project is pre-configured for **single-threaded Godot 4 Web export** (`variant/thread_support=false`), so it runs smoothly in any student's browser (Mac, Windows, Chromebook) directly from **GitHub Pages** with **$0 hosting cost** and **$0 API cost**!

### Automatic Deployment via GitHub Pages (No Local Build Required!)
1. Create a new public repository on GitHub (e.g., `angels-camp-jumping-frog`).
2. Push this entire project folder to the `main` branch:
   ```bash
   git init
   git add .
   git commit -m "Initial commit: Angel's Camp Jumping Frog game"
   git branch -M main
   git remote add origin https://github.com/<YOUR_USERNAME>/angels-camp-jumping-frog.git
   git push -u origin main
   ```
3. In your GitHub repo, go to **Settings -> Pages -> Build and deployment -> Source** and select **GitHub Actions**.
4. Open the **Actions** tab and run (or wait for) **Export Godot 4 Web Game to GitHub Pages**.
5. Within ~2 minutes, your playable game is live at:
   `https://<YOUR_USERNAME>.github.io/angels-camp-jumping-frog/`
6. Share that link directly with your students!

*(Alternative: Export `Web` from Godot 4 locally into `build/web/` and upload the zipped folder to **itch.io** or **Netlify Drop**.)*

---

## Running Locally in Godot 4
1. Download **Godot 4.3+** (Standard version, ~60 MB, free & open-source) from https://godotengine.org/download.
2. Open Godot -> **Import** -> select `project.godot` in this folder.
3. Press **F5** (Play) to explore Angel's Camp!

---

## Hybrid RAG Engine ($0 Offline Default + Optional AI)
All story passages, biography notes, and course lecture material live in `data/knowledge_base.json` and are indexed with a real **BM25 + synonym-expanded RAG retriever** (`scripts/rag_engine.gd`).

Click **RAG / Settings** inside the game to switch modes or inspect retrieval:
- **Local Offline RAG (Default — Free, $0):** Runs 100% client-side in the browser or desktop with zero API keys and zero token costs.
- **Local Ollama LLM + RAG (Free Desktop):** Connects to a local Ollama server (`http://localhost:11434/api/chat`) while grounding replies in retrieved chunks.
- **Google Gemini API + RAG (Optional):** Enter a Gemini API key locally (stored only in user browser/local config, never committed to git) for open-ended AI dialogue.
- **RAG Chunk Inspector:** Toggle on to display the exact retrieved `knowledge_base.json` chunks and BM25 scores beneath every NPC reply—great for classroom discussions of how RAG works!

---

## Teacher Answer Key & Scoring Rubric (2,575 pts max)

### 1. The Unprompted Story Puzzle (650 pts)
*Students receive NO quest markers or prompts telling them what to do.*
- **Buy Quail Shot** at Calaveras General Store ($2, listed neutrally alongside cornmeal, gold pans, candles, tobacco, etc.). *(Optional: pick up the Tin Teaspoon on the tavern bar counter or buy one at the store for +50 pts bonus.)*
- **Ask Jim Smiley for a frog** (+100 pts): Talk to Jim Smiley on Main Street and tell him you don't have a frog / ask him to get you a frog for the $40 wager. Smiley puts up his $40, leaves his **Little Lattice Box**, and walks east across the bridge to the swamp.
- **Feed Dan'l Webster quail shot** (+200 pts, +50 pts with Tin Teaspoon): While Smiley is away, inspect the **Little Lattice Box** and use the Quail Shot (or type `"feed him quail shot"`).
- **Win the Jumping Frog Contest** (+300 pts): When Smiley returns with your swamp frog (or after clicking *Wait for Smiley*), start the contest. Your frog hops off while Dan'l stays planted solid as an anvil and belches out the shot!

### 2. The "Stranger in White" Easter Egg — Mark Twain (700 pts)
Seated quietly in the dim back corner booth of Angel's Tavern wearing his white suit and puffing a corncob pipe (initially labeled only **"Stranger in White"**):
- Get him to mention his **childhood along the Mississippi River** (+150 pts)
- Get him to mention his **work as a journalist in Virginia City** (+150 pts)
- Get him to mention ***The Adventures of Tom Sawyer*** (+150 pts)
- Get him to mention ***Adventures of Huckleberry Finn*** (+150 pts)
- Uncover all four milestones (+100 pts Master Interviewer bonus)

### 3. Exploration (300 pts)
- Discover **The Frog Pond at the edge of town beneath the pines and aspens** (east across Angels Creek bridge) (+200 pts)
- Discover all 5 major Angel's Camp landmarks (Tavern, General Store, Big Flume, Corral & Camp-Meeting, Frog Pond) (+100 pts)

### 4. Literary & Course Knowledge Points (925 pts)
Earned naturally by discussing the story & lecture concepts with Simon Wheeler, Mark Twain, Parson Walker, Jim Smiley, and Sluice-Box Pete:
- Asking Simon Wheeler about **Rev. Leonidas W. Smiley** (+100 pts)
- Discussing **Jim Smiley's betting compulsion** (+50 pts)
- Recalling **Parson Walker's sick wife** / two-and-a-half bet (+75 pts)
- Recalling the **fifteen-minute nag** (+75 pts)
- Recalling **Andrew Jackson the bull-pup** and the circular-saw dog (+75 pts)
- Discussing **Dan'l Webster's** education & political namesake (+75 pts)
- Hearing Wheeler's **yeller one-eyed cow** yarn (+50 pts)
- Discussing **Samuel Clemens / "two fathoms"** pen name origin (+75 pts)
- Discussing **"The Gilded Age"** / *Pudd'nhead Wilson* / *The War Prayer* (+75 pts)
- Discussing **vernacular dialect, deadpan delivery, & frame narrative power** (+100 pts)
- Discussing **Twain's Four American Archetypes** (+75 pts)
- Connecting Twain to **Irving, Franklin, Apess, Douglass, & "sivilization"** (+100 pts)
