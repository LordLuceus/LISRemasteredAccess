# LIS Remastered Access (early development)

A screen-reader accessibility mod for *Life is Strange Remastered*, ported from
LISAccess for the original game. Automatic walking builds on the remaster's
native navigation system.

**Current state: early.** Speech and braille, menu narration, the object scanner,
automatic walking, dialogue choices and the scene-specific assistance described
below are implemented. Coverage is still incomplete.

## Installing the tester package

This package is for the **Windows Steam version of Life is Strange Remastered**,
not the original Life is Strange or Before the Storm Remastered. It targets Steam
build **11330282**. Other stores, game builds and operating systems have not been
verified. Windows 10 or 11, 64-bit, is required. Install the current
[Microsoft Visual C++ x64 runtime](https://aka.ms/vs/17/release/vc_redist.x64.exe)
if it is not already installed.

1. Close the game and extract the ZIP to a temporary folder.
2. In Steam, open the game's Properties, Installed Files, then Browse. Open
   `LIS`, then `Binaries`, then `Win64`. This folder contains
   `LiS-Win64-Shipping.exe`.
3. **If `dwmapi.dll` or a folder named `ue4ss` already exists there, stop.** Ask the
   maintainer about updating or combining mods rather than overwriting another
   installation.
4. Copy **the contents of the package's `files` folder** into `Win64`: `dwmapi.dll`
   and the `ue4ss` folder. Do not copy the enclosing `files` folder itself.
5. Start your screen reader, then launch the game normally through Steam. Startup
   can take about a minute; the first menu announcement is **Click To Start**.

No development tools, Python or test launcher are needed to play. The package
does not include game assets and does not supply or replace save files.
The game continues to save your progress normally. Back up your own saves before
testing, especially if continuing an existing playthrough.

For a fresh installation made using these instructions, uninstall with the game
closed by removing the `dwmapi.dll` and `ue4ss` folder you copied. Do not remove
those if you subsequently added other mods to them; ask for help instead.

### What to test and report

Try menus, scanner navigation, interactions and repeated conversations using your
usual input device. Report the episode, scene, selected object or dialogue,
exact announcement, and keyboard or controller used. Include the package version
from `package-manifest.json`.

After a failure, copy `ue4ss/UE4SS.log` from the installation folder **before
launching the game again**. Send it privately to the maintainer: it can contain
local paths and dialogue spoilers. Do not post saves or crash dumps publicly.

Players have completed Episodes 1–3 with the mod. Episode 4 has English
descriptions through the ending. In-game checks reached all 19 chapter
starts and tested selected branches and interactions. The full episode
hasn't been tested in a single playthrough with the new descriptions.
See the limitations in the relevant sections below. The pool guard bypass is
**on by default**; F3 during his patrol lets you turn it off.

Third-party terms and source availability are described in
[Third-party licences](THIRD-PARTY-LICENSES.md). [The changelog](CHANGELOG.md)
records player-facing changes.

## Playing with the mod

Launch the game from Steam as usual. Once the mod is installed it is active on
every launch. Scanning and narration work alongside the game's normal controls;
automatic walking and interaction shortcuts act when requested. The game saves
normally; the mod does not edit your save files.

- Startup text notices are read as they appear: the fictional-content disclaimer
  and copyright, middleware notice, health warning and autosave notice. Their
  speech is queued so the next splash does not cut the previous notice short;
  it can continue after the screen changes. Entering a menu or deliberately
  rereading with Home interrupts normally. Logo-only screens stay silent.
- At the title screen it says **Click To Start** once the game accepts a key,
  without automatically interrupting queued notices.
- The **“Life Is Strange is a story based game…”** message is read when its
  episode-opening screen appears. Home rereads a notice while it is displayed;
  Ctrl+Home repeats the last announcement. Game timing and controls are unchanged.
  Startup text notices and the episode-opening message have been verified in-game.
- In the main menu and settings it reads the highlighted option as you move.
  Menus move with **W** and **S**, the arrow keys, the D-pad or the left stick.
- Settings read their name and current value, such as "Vsync, On" or
  "Master, 80 percent". Changing a value with **A** and **D** reads just the
  new value. **Enter** on Gamma opens the gamma screen, which reads the game's
  instruction and the current level.
- The Episodes screen reads the episode and the highlighted option, and the new
  episode as you switch with **A** and **D** or the arrows. For Episode 4,
  the reader describes the cover after the highlighted option. In Restart
  and Collectible Mode it describes the selected chapter photo after the
  title and any collectible count. **Home** repeats the current picture.
- Dialogue choices remain readable when you speak to someone again, with the
  buttons for your active input device. Home repeats the current choices. If a
  keyboard choice has changed before it can be selected, the reader asks you to
  listen to the current answers rather than choosing an old one.
- Saved games read each slot's name, episode, chapter and date, or "New game".
- Confirmation dialogs read their question and how to answer, such as "Quit the
  game? Enter to confirm, Escape to cancel" (A and B on a controller).
- **Home** rereads what is on screen now, for example the current countdown.
- Return to the main menu before closing the game window. Closing a loaded scene
  directly can trigger an existing native shutdown crash.

### First-run privacy and terms

The consent dialog reads its greeting, both checkbox states, and whether **OK**
is available. Its first readout queues behind startup notices; later state changes
read only the changed items. **Home** rereads the complete dialog, and **F1**
(hold left-stick click and press D-pad up) explains the controls for your device.

| Keyboard | Controller | Action in the consent dialog |
| --- | --- | --- |
| Enter or Space | A | Check the next unchecked item: Privacy Policy, then Terms of Service. Once both are checked, confirm. |
| 1 | X | Open the game's Terms of Service link |
| 2 | Y | Open the game's Privacy Policy link |

These are the game's native confirmation steps: they check items rather than
toggling them off. Nothing is checked or accepted automatically. Document links
use the game's own opening actions. An alternate in-game legal-document viewer
is not yet narrated. The keyboard consent flow and both native browser links
have been verified in-game.

## In play: the scanner

The scanner lists the objects you can interact with, plus a scene's goal where
the game has nothing to interact with (the opening nightmare's lighthouse),
nearest first. It follows the story: objects appear when the game makes them
available, not before. Exits are listed too, named after the game's own prompt
("Go To The Main Campus, exit"): walk to one with Shift+Home. When you step into
it the mod reads the game's prompt with the key to press ("Go To The Main
Campus, Space"); press Space, or A on a controller, to leave.

Max's thoughts and objectives ("I need to get Victoria out of my way") are read
when they change.

| Keyboard | Controller | Action |
| --- | --- | --- |
| Page Down / Page Up | D-pad right / left | Next / previous object (hold to repeat) |
| Home | D-pad up | Reread the current close-up, movie or supported scene description, or describe the selected world object with fresh distance and direction |
| Ctrl+Home | Hold left-stick click, then D-pad right | Repeat the last announcement |
| Shift+Home | D-pad down | Walk to the selected object; press again to stop |
| F | Left-stick click | Turn toward the selected object |
| 1 to 4 | Face buttons | Answer a dialogue choice, or use the focused object's actions, as announced |
| F1 | Hold left-stick click, then D-pad up | Help: the mod's keys for your device |
| F2 | Hold left-stick click, then D-pad left | Preview the control, pool-guard and rewind cues and say what they mean |
| F3 | Hold left-stick click, then D-pad down | During the pool guard's patrol (Episode 3): turn hiding from him on or off |
| F4 | Hold left-stick click, then click the right stick | Room filter on or off: off lists every object nearby, for a room the filter misses |

An object is read with its distance, direction from where you are facing, height
when it is more than 1.5 metres above or below, and its place in the list, for
example "Mail, 1.5 metres, ahead, 3 of 38". Objects with the same name get
letters ("Door, A", "Door, B") that stay with the object as you move. The
selection stays on the same object when the order changes.

Scanner movement commands work only in play; the D-pad navigates menus normally.
The left-stick chords for help, repeat and sound preview also work in menus and
cutscenes. These chords do not consume the buttons: the game may still move its
highlight or perform its usual action.

### Rooms

In supported rooms in Episodes 1–4, the first scanner read with Home (D-pad up)
includes the room description after the selected object. Cycling objects and
later reads stay brief; entering another room makes its description available
on the first scanner read there.

Indoors, the scanner lists only the room you are in, plus its exits and the
doors that lead out of it, including ones you have just come through, such as
the sliding door back in from the garden. A room reached through an open
connection can be listed as a way, such as "Way to the bathroom". A listed
door represents its own opening, not every entrance to that room. For example,
the garage's eastern entrance stays available while the hall door is locked.
When a usable interactable is available in the destination room, a way walks
toward that object using the same routing as selecting it with F4's room filter
off. It uses the object's approach point and the normal navigation fallback,
not a saved custom route. It does not activate the object. If no suitable
interactable is available, the existing doorway route remains the fallback.
Look and Test door entries remain available; their presence does not mean the
door is passable. Ways refresh
after movement or within a few seconds, including when none were found.
Arrival at a room way checks the actual room, not just distance to its doorway.
The older doorway route's garage entry, return and near-hall boundary were
verified in game with the filter on. The interactable-backed ways have also
been tested in play and have offline regression coverage. Room-way
discovery still depends on the game's navigation and room geometry;
not every connection is guaranteed. Opening/closing-door transitions and
performance in larger scenes have not yet been verified.
The first time you use the scanner in a room, it tells you how many objects
there are in all when the filter is hiding some ("21 in all; F4 shows
them."). F4 (or hold the left stick and click the right stick) switches the
filter off and lists everything nearby; press it again to switch it back on. When you cross into another room the
mod says its name ("Corridor.", "Max's room."). Doors are named for the room
they lead to ("Science room door"). The junkyard and campus are listed whole.

In Episode 3, the scanner and room descriptions distinguish reception from
the principal's office.
At the pool it distinguishes the lobby, both locker rooms, their showers,
the control room and the deck. Select a "Way to" entry to change areas.
The hall and hiding cues remain available when the scene calls for them.
These boundaries are estimates from recorded walks. F4 still exposes the
full list if an object appears on the wrong side of a wall. With filtering
off, the scanner estimates walking distance via known connections between
these areas. Selecting a pool object across rooms follows the same area
entrances automatically. Direction still points at the object. Where no connection is
known it gives the usual straight-line distance.

### Autowalk

Shift+Home (or D-pad down) walks Max to the selected object, using the game's own
paths and the spot the game expects you to stand at. If the direct way crosses a
closed door, it goes around through an open one and tells you so. It says when it
starts and when you arrive. Moving yourself (W, A, S, D, the arrow keys or the
left stick) or pressing Shift+Home again stops it. If an ordinary walk stalls after making progress, Max retries once.
In the pool, a second retry is possible if the first brought her at least
30 cm closer to the current waypoint. If she stays stuck, the mod searches
for a route using collision checks.
The cliff guide and prescribed doorway paths keep their own retry rules. It also stops if the game takes
over, and tells you so.

Walking to an object stops once you are close enough to use it, which for
some objects is a long way off: the truck in the diner parking lot can be
photographed from over 20 metres away, so that is where autowalk takes you.
If even that can't be reached, autowalk says "No way to" the object, takes you
as close as you can get, and says how many metres away it still is.

The collision search checks the space between steps and tries a finer
grid at narrow gaps. It can still fail when a path is closed, the search
reaches its limit, or the game cannot confirm clearance.

Some places have no walking paths from the game, such as most of the
Dormitories lawn. There the mod works out its own way around obstacles, which
can take a moment: you hear "Finding a way to" and the name. If it says "No
route" where you know you can walk, try again from a few steps away or from
another object; please report it, as the log records why. Places the story
hasn't opened yet also say "No route".

In the opening nightmare, select the Lighthouse and walk to it: the scene goes on
when you reach it.

### The cliff nightmare (end of Episode 1)

This scene has no walking paths and only one object, the newspaper at the end,
so the scanner offers a single entry instead: **Guide**. It always points at your
next step along the doe's route, and walking to it with Shift+Home carries on by
itself from step to step ("Next: follow the doe, step 3 of 14"). The newspaper is
listed on its own once you reach it.

- **Hazards** are announced as they happen: falling rocks, the falling tree,
  rolling logs and the lighthouse. If one catches you, the guide says
  "Caught" and tells you to rewind; rewinding back to an earlier step puts the
  guide back on that step.
- **The logs:** the guide takes you into the shelter and waits there. When it
  says the logs have passed, start it again.
- **The lighthouse:** the guide waits for the tree to fall, then goes. You will
  probably be caught at the hole the first time. Hold rewind (R, or the left
  trigger) when the guide says so, and let go when it says "Let go"; the game
  puts you back before the tree, and the guide walks again by itself. If you are
  caught again close to the newspaper, rewind and let go when told once more.
  Running makes no difference here.
- At the newspaper the guide says so: read it to finish the episode.

### Helping Chloe shoot (Episode 2, junkyard)

For the first two bottles you tell Chloe where to aim after seeing her miss.
Right after she fires, the mod says where the shot went ("Chloe's shot went
wide, to the left of the bottle."); rewind and choose the direction. It does
not name the answer.

For the third and fourth bottles you choose what Chloe shoots by aiming the
camera at it. While you choose, the scanner lists only the things she can
shoot (the blue plank, monitors, barrel and rim; then the gas tank, bumper,
windshield and tire). Select one with Page Up or Page Down and press F to turn
the camera to it; the game then names it ("Rim. 1, Shoot.") and 1 shoots. The
mod does not say which one works.

### The principal's office (Episode 3)

When control returns after Chloe opens the doorway, press Page Down (D-pad
right) for "Other side of the principal's door", then Shift+Home (D-pad
down) to walk through. The crossing gets priority while the opening is clear.
Wait for the arrival announcement before rewinding. The walk checks that Max
has cleared the doorway. A closed door stops the walk.

If Max is pinned against the displaced door beside the desk, starting this
walk can reposition her a short distance within reception. The mod checks
for clear floor and a walkable path first. Max still walks through the opening.

Rewind as soon as you hear the arrival announcement. Keep rewinding until
you hear "You can unlock the door now." Press Page Down (D-pad right) for
"Principal's office door", then F (left-stick click) to face it. Use the
door's Unlock action from inside.

### Hiding from the guard at the pool (Episode 3)

After you and Chloe leave the water, the scanner lists "Way to the hall".
Start autowalk once. Max follows the open route through the locker rooms
to the double doors. When you hear "Leave The Swimming Pool", press the
announced key to continue.

By default the guard can't see you, so you can walk out once he has gone.
The mod says so when his patrol starts. This bypass applies to this pool patrol,
not to other dangers or later scenes.

To hide from him yourself, press F3 (or hold the left stick and press D-pad
down) during the patrol. Then:

- the "spotted" sound means his view will reach you within a few seconds;
- "Hiding spot" in the scanner is a place he won't see for the next ten
  seconds; autowalk there;
- the calmer "hidden" sound means you're out of his view again.

Press F3 again to stop him seeing you.

### Focusing a photo

Some scenes ask you to bring an old photo into focus (the first comes at the
end of Episode 3, in Max's room). The mod reads the game's instructions. There
are two pictures to focus, each with its own control: A and D (or the left
stick) for one, the left and right mouse buttons (or the right stick) for the
other. Each has its own tick: a soft wooden click slightly to the left for A
and D, a brighter metallic tick slightly to the right for the mouse buttons.
A tick speeds up as its picture sharpens, and is fastest at the sweet spot.
The controls turn round like a dial, so if the ticks slow down you have gone
past it. Stop each control at its fastest ticking.

In Episode 4, if the camera stays on Chloe's face, look down and left
toward the album on the bed until you hear **Focus On The Photo**.
The puzzle instructions also describe the childhood photo.
Press **Home** or **D-pad up** during focusing to hear its description again.

### When the game takes over

A soft descending tone plays when a cutscene takes control of Max, and an
ascending one when you get control back. While the game has control, the scanner
and autowalk do nothing. Ctrl+Home still repeats the last announcement.

### Movie descriptions

This candidate adds automatic English visual descriptions to the two pre-rendered
story movies near the end of Episode 1, including the ending montage. They follow
the movie's playback position, not a timer started when Max loses control. Dense
dialogue is left alone; descriptions use gaps in the shipped English subtitle
timings. Very slow speech settings can still overlap the next line of dialogue.

Home, or D-pad up, rereads the latest description while a movie is showing. Before
the first description it says that none has appeared yet. F1, or left-stick click
with D-pad up, gives the controls for your current device. Other announcements can
replace narration, and a later timed description can replace an older readout.

Description speech stops when the movie disappears, pauses, or the game loses
focus. Returning does not play missed descriptions in a rush. This does not add
pause or skip controls, or promise that the game itself pauses when unfocused.
Episode 2 adds English tracks for the two storm visions and both eclipse endings.
Episode 3 has English movie tracks for the recap, campus at night, changing photographs, ending and teaser. In-engine narration follows Max from her dorm to the changed Price house. It covers the swim, the family argument, the RV investigation and the childhood visit, including the major choice outcomes.
Episode 4 adds tracks for the recap, family photographs, both versions of
the driveway, the daytime junkyard and the teaser. In-engine descriptions
follow the changing Price house, the investigation, the party and the
return to the junkyard. They include alternate outcomes at Chloe's bedside,
in the boys' dorm and at the RV. Some short descriptions of important
actions can overlap characters other than Max.

English in-engine narration also covers the Episode 1 classroom.
In Episodes 1–4, visual context follows the spoken answers at dialogue choices.
Entering a playable room gives its layout. The diner prediction plays at the
speed of the current demonstration, including after rewind. Descriptions include
the railroad rescue, alternate rooftop outcomes, office accusations and both
eclipse endings.

**Integration status:** the native playback clock, all three descriptions in the
first movie and keyboard rereading have been exercised in-game. The first movie
also completed normally through its story sequence. Ending-montage playback has
also been player-tested. Controller input and pause/focus handling have
offline coverage only. The native clock reader requires the supported game build.
Episode 2 has live checks for selected scenes and the Kate-alive ending, not
every story branch. Its recap and teaser tracks have not been observed playing
in-game. The detailed coverage ledger is in the source checkout at
`descriptions/episode2-coverage.md`, not in this tester package.
The Episode 4 checks included the beach, the family photo montage, the
investigation board and the junkyard movie. The Windows build tested
here skips the Episode 4 recap and teaser. Both files have description
tracks, but the game must play the movie for you to hear them. See
`descriptions/episode4-coverage.md` in the source checkout for the branches
reviewed and the limits of live testing.

#### Customizing movie descriptions

Bundled tracks are plain UTF-8 SRT files under
`ue4ss/Mods/LISRemasteredAccess/Scripts/cutscenes/tracks/en/episode01/`:
`bik_e1_6a_dialend.mp4.ad.srt` and `bik_e1_7a_snowing.mp4.ad.srt`.
Episodes 2–4 use the adjacent `episode02/`, `episode03/` and `episode04/` folders.
To override a track, copy it to the same language/episode path under
`Scripts/cutscenes/overrides/` instead. An empty override disables that movie's
descriptions. Overrides are not owned or replaced by the deployment script.
Restart the game after editing a track.

Cues are numbered consecutively from 1, have non-overlapping start/end times,
and contain plain prose, not subtitle markup. End times are the last opportunity
to **start** a description. The bundled English tracks also stop the narrator
when dialogue resumes. A requested reread waits for the next gap.
Leave enough time for the sentence to finish before dialogue resumes. Malformed
tracks are rejected as a whole. Tracks are selected by the actual movie filename
and current text-language code; there is no automatic English timing fallback
for another language. Additional tracks can cover other story movies played by
the same game player, but adding a file does not make an unrelated video player
or a real-time cutscene supported.

### Episode 1 scene descriptions (candidate)

On the first classroom visit in Episode 1, three short descriptions introduce
the room, Stella retrieving her pen, and Taylor throwing a paper ball at Kate.
They follow the scene's actual playback position. Brief overlap with Jefferson's
lecture is intentional; the reader reserves Max's scripted speech windows and
stops its own narration before her next line, even if a slow readout is unfinished.
It never pauses, skips or mutes the game's dialogue.

Home or D-pad up rereads the latest scene description. A request during Max's
protected lines waits; before the first description, it waits for that description.
Ctrl+Home and the controller repeat chord also respect this protection when
repeating scene narration. F1 or left-stick click with D-pad up gives contextual
help. New visual cues may replace an older readout. Requests expire when the intro
ends; old scene descriptions are not replayed over a later conversation.

Pausing, opening a menu, losing focus or rewinding stops scene narration. Returning
does not play missed descriptions in a rush. A description can finish across the
intro's camera-sequence transition instead of being cut off just because that
segment ends. Normal scanner controls resume afterwards.

Consequence, new-fact and saving notices wait while narration owns speech.
Pausing preserves notices already waiting; they are announced once after returning
and after narration releases speech. They are not carried into another loaded
scene or replayed after a save reload.

The reader requires English in the game's language settings. On the return to class,
Max's desk description fits between her English lines. A disposable-profile
playthrough reached all three first-visit cue windows with the game in focus.
Slow-reader cancellation and input timing have offline regression coverage.

English scene descriptions follow the remaster's playback clock. The table
follows the story sections in the [Episode 1 transcript](https://life-is-strange.fandom.com/wiki/Episode_1:_Chrysalis_-_Script).

| Story section | Examples of what the reader describes |
| --- | --- |
| Opening nightmare | Max on the rain-soaked path, the tornado, the boat striking the lighthouse |
| Blackwell | Both classroom visits, the butterfly, the bathroom confrontation, the fire alarm and Wells's questioning |
| Main campus | The fountain, students on the lawn, conversations, Trevor's skateboard tricks and Brooke's drone |
| Dormitories | Students on the steps, Samuel's ladder, the paint falling and Victoria's reaction |
| Girls' dormitories | Max's room, Juliet guarding Dana's door, the printed email and Warren's flash drive |
| Dormitories with the flash drive | Alyssa and the football, David confronting Kate, taking the photo or stepping in |
| Parking lot | Warren reaching for a hug, Nathan's attack and Chloe's pickup |
| Chloe's car | The conversation in the cab, Max's broken camera and the arrival at the house |
| Chloe's house | Rachel's photo, the garage tools, Chloe giving Max a camera, dancing and the alternate outcomes when David enters |
| Lighthouse | The doe, the trail, Chloe overlooking the bay and the conversation on the cliff |
| Second nightmare | Falling debris, the doe crossing the gap, the newspaper and the storm over the bay |
| Epilogue | The first snowflakes, people across Arcadia Bay watching the snow, and the red binders |

Descriptions use gaps in the English dialogue where possible. Brief cues can
overlap another character where the dialogue leaves no gap, including during
Principal Wells's questioning. Both branches reserve Max's recorded lines.

At the backyard swing and living-room couch, Max sits down and remembers a
conversation with Chloe. Stay seated to hear descriptions of the repeating
shots after their voices finish.

During exploration, the reader announces the setting when it detects a room change. Your first **Home** or **D-pad up** scanner readout in an
Episode 1 location also describes the surroundings in English. The selected
object and its direction come first. For close-ups such as the bathroom graffiti
and Max's teddy bear, this command also describes the object before you choose
Look and hear Max's thoughts.

For supported objects that stay in the world when you choose **Look**, Home
or D-pad up also reads an English description. These cover Episode 1 objects
and characters across the school, campus, dorms, parking lot, Chloe's house
and lighthouse. Episode 2 covers the dorms, campus, diner, junkyard, railroad
and school. The dorm slates and junkyard inscriptions reflect what has been
written or erased. Episode 3 covers the dorms, school, pool, Price house, diner
and Frank's RV. You can read the locker-room graffiti, the message on Taylor's
board and the meal Joyce made for Max. In Chloe's bedroom, Home or D-pad up
distinguishes the blue desk drawer from the dresser drawer. Opening the desk
drawer also triggers its description. Use Home or D-pad up to check doors,
switches and hiding places before acting. Searching the office drawers or
opening the RV vents also gives a description.

Episode 4 includes the two versions of the Price house, the hospital,
Blackwell, the beach, the old farm and the party. Use **Home** or **D-pad up**
to check an object again after it changes. If a bird flies out of the
bathroom, the scanner lists **Blue jay on the banister** while it's there.
Walk toward the bird to follow its next flight.

After the meeting with Frank, select **Leave The Beach** in the scanner
to find the game's exit prompt. Its location depends on how the meeting ends.
Use **Home** or **D-pad up** on this exit to hear where Chloe is waiting.
If the scanner lists a person or animal as a landmark without a **Look**
action, those same buttons describe what Max can see.

On the barn floor the scanner lists patches of straw. **Home** or
**D-pad up** describes what you can see there. Walk onto a patch to
bring up the game's **Search** action. At the fence outside, the bird can
take off just after **Photo** becomes available. The automatic prompt gives
the button and action first so you have time to take the picture.

After the lock breaks, Max can end up under the loft with her path
blocked. The game still treats her as upstairs. The room reader
describes this position if it occurs. We saw it three times, including
on the first climb. Quick Undo restored the lock but left Max on the
floor. On other runs Max stayed in the loft and could jump down normally.

At the party, the scanner lists objects in your section. To hear the full
nearby list, press **F4**. On a controller, hold left-stick click, then
click the right stick.

On the night visit to the junkyard, the scanner lists two destinations.
One is **Junkyard hideout**. Use **Home** or **D-pad up** inside to hear
what's written on the wall. The wording depends on your earlier visit.

The first use of each in-world Look branch adds its description
once playing dialogue has finished. Loading a save with completed Looks does
not announce them again; select an object and use Home or D-pad up to reread it.
Manual readouts and repeat also wait for playing dialogue, even with subtitles off.

Changing objects use their current story state: these include Kate's and Max's
slates, the dusty RV window, Victoria's photographs and the garage tool case.
To hear Kate's message before deciding whether to draw on it, select her slate
in the scanner and press Home. Read it again after drawing or rewinding to
hear what is there now. If the state is unknown, the reader does not guess a
description. Where a Look already has a timed scene description, that track
remains in use.
To add or customise captions in a source checkout, see
`descriptions/world-objects.md` there. That developer guide is not bundled in
the tester package.

In some conversations, the camera holds while Max chooses an answer. The
reader announces the answers first, then describes the shot. For example,
it describes Daniel when he asks to sketch Max. Selecting an answer stops
the readout so the next line can be heard.

### Facing and interacting

F (or clicking the left stick) turns the camera toward the selected object. It
corrects its aim a few times, as the camera moves, until the game focuses the
object or about two and a half seconds pass.

Whenever the game focuses an object, whether you faced it, walked up to it or
aimed yourself, the mod says its name and the actions the game offers, with the
keys for them: "Journal. 1, Look, 2, Read." on the keyboard, or "Journal. Y, Look,
A, Read." on a controller. Press the number (or face button) to do it. The same
object is not announced again for three seconds.

If facing ends with "Not focused", the game is not offering that object right
now. It can be too low for the camera to reach, or not available yet in the
story: in the opening classroom, the other objects on your desk only open up
after you look at the photo.

### Episode 4 investigation board

In Chloe's room, browse groups with **Page Up / Page Down** or **D-pad
left / right**. Walk over with **Shift+Home** or **D-pad down**. When the
group you want has focus, press **1** or the announced **Investigate** button.

Once the group opens, **D-pad left and right** aim the camera at the
previous or next clue. Wait for the reader to announce the face buttons,
then press the one you want. If you hear “Not focused,” the game hasn't
confirmed that clue as the target. Press **D-pad up** to check again.

| Keyboard | Controller | Action |
| --- | --- | --- |
| Page Up / Page Down | D-pad left / right | Previous / next clue, wrapping at either end. The D-pad also moves native focus. |
| 1 | Native Look button | Look, when offered |
| 2 | Native action button | Select, Deselect, Unlock or Read, when offered |
| Home | D-pad up | Repeat the clue and actions, or describe the open picture |
| F1 | Hold left-stick click and press D-pad up | Hear controls for the board, picture or lock |

The reader announces whose clue it is, its number, its position in the
current list and whether it is selected. The clue number stays the same
within a stage even when other clues drop out of the list.
The first readout also describes the layout of that board. **Home** or
**D-pad up** describes the picture under the cursor and repeats the layout. On the final board
you can inspect the party flyer without using a selection slot.

The game checks your selections and returns you to the room between stages.
The phone uses the same digit controls as the garage lock below. In the
message viewer, use A and D or D-pad left and right to turn pages.

### Garage combination lock

The garage padlock announces its displayed code when you open code entry.
In Episode 4, the reader also describes the lock, Nathan's phone and the
underground keypad. When the game shows a recognizable result, the reader
announces the change. Editing a digit keeps the readout short.
Initially no wheel is selected; the mod says so rather than assuming the first.
If a screen cannot be read safely, it announces “Combination lock: digits
unavailable.” Home repeats that message; the game's normal controls still work.
After you select a wheel, its current value is followed by its position, for
example "0, digit 1 of 4." Changes are announced as you edit. Opening the lock
does not read instructions; press **F1** for lock help, using the active device.

| Keyboard | Action |
| --- | --- |
| A / D or Left / Right | Move to the previous or next wheel, wrapping at the ends |
| W / S or Up / Down | Change the selected digit |
| Home | Read the full entered code and current selection |
| Enter | Submit through the game's normal code check |
| Escape | Cancel and return to play |
| F1 | Read the lock's controls for the active device |

On a controller, use the **D-pad or left stick**: left/right selects a wheel,
and up/down changes its digit. **A** applies and **B** goes back. The existing
help command—hold left-stick click and press D-pad up—also reads lock help.
The game still receives that Up input and may change the digit. Its announcement
does not interrupt help; the reader keeps the updated value. Release Up before
resuming normal edits. Use F1 if you want help without sending Up to the game.

The game keeps its normal voiced feedback for an incorrect code. Reopening
starts with the game's fresh digits. The mod leaves finding and entering
the solution to you. You can still use the crowbar on the garage lock.

Keyboard tests in Episode 4 covered editing, submitting an incorrect code,
cancelling and reopening. We also opened the garage lock, unlocked the
phone by both routes and opened the underground door using the keyboard. Controller
bindings follow player reports. We haven't tested these screens with a
mouse or controller.

### Dialogue choices

When answers appear in a conversation, the mod reads them with their keys:
"Choose: 1, You're asking me?, 2, I did know..." Major choices (the ones the
game marks with its own music) start with "Major choice". Each list is read once
after its updates settle. Press the number to answer; Home reads the current list,
while Ctrl+Home repeats the last announcement. On a controller the face button
for each answer is named instead, and pressing it works as usual.

The visual description after the answers is spoken again only when it changes,
not for every reply in the same conversation. Returning to free movement or
changing locations resets this, so a later conversation gets its description.
Home still reads the full current answer list; Ctrl+Home repeats what was last
announced, including the description if that announcement contained it.

### Tutorial prompts

When the game shows a tutorial prompt, the mod reads it once, without cutting
off other speech; Ctrl+Home repeats it. On a controller the button pictures are
named ("Use the left stick to move", "Hold the left trigger to rewind").

The classroom prompts that tell you to hold the mouse button and drag towards an
action are replaced with the mod's own steps: select the photo (or the camera)
with Page Up or Page Down, press F to face it, then press the announced key for
Look (or Take Selfie). On a controller they use the D-pad, the left-stick click
and the announced button.

### Close-ups

When you open a picture, letter or other close-up, the mod first reads a visual
description when one is available. If the picture also has text, the announcement
ends with **Has text version.** Use the game's **Read** action—Enter on keyboard,
A on controller—to enter Read mode and hear that text. Escape or B returns to
the picture and its description. Pictures without text keep their automatic
descriptions; no extra description shortcut is needed.

On pages with a timed English line from Max, the automatic description waits
for her to finish. On Max's laptop this applies separately to the sketch,
camera website and email. Turning a page or closing the picture stops its
automatic narration.

**Home**, or **D-pad up**, rereads the current view: the description in picture
mode, the text in Read mode. **Ctrl+Home** (on a controller, hold the left-stick
click and press D-pad right) instead repeats the last announcement, including
help. F5 is no longer used. Page controls remain native, with page position spoken
last. F1 gives the controls without adding instructions to each opening readout.

**Picture descriptions are still in development.** English descriptions cover
photos, postcards, posters, documents, computer screens and maps from Episode 1's
school, campus, dormitories, Chloe's house and cliff. Episode 2 adds the pictures
in Kate's room, Max's research, Chloe's pocket contents at the diner, and the
photos and flyers in the junkyard and at Blackwell. Episode 3 adds 136 images,
including the student records, David’s surveillance files and Rachel’s letters
and photographs from Frank’s RV. Episode 4 adds 200 picture entries, including
the family paperwork, the evidence boards, Nathan's messages and the
photographs in the red binders. A picture with neither text nor a
description says so. Automatic and on-demand descriptions work with either
input device. D-pad left/right retain the game's
page controls; outside the viewer, D-pad up still reads the scanner selection.
Description-first reading, native Read mode and contextual rereading have been
tested in game. Playtesting also covered a broad sample across the dorms,
campus, Chloe's house and cliff, including pictures with multiple pages.

### The journal

Open the journal as usual (Tab or J, or View on a controller) and switch tabs
with Q and E (the shoulder buttons). Each tab announces its name and its first
item. Then:

| Keyboard | Controller | Action |
| --- | --- | --- |
| Up / Down | D-pad up / down | Previous / next item (hold to repeat) |
| Home | No separate shortcut | Reread the current photo in Photos |
| Ctrl+Home | Hold left-stick click, then D-pad right | Repeat the last announcement |

- **Diary:** one paragraph at a time, down the left page and then the right,
  using the game's page layout, followed by the current objective. The page
  number is read when you change page. Backing out of the diary opens the list
  of days, read as you move.
- **Characters:** the highlighted character as you move through them. A profile
  reads one paragraph at a time. The picker is a grid that can skip people when
  moved by key; open any profile and use Left and Right to go through the rest.
- **Messages:** each contact, with how many messages are unread. A conversation
  starts at the latest message ("Kate, 09/25 10:51 am: Hey Max u around?") and
  Up goes back through older ones. New messages are announced as they arrive.
- **Photos:** choose an episode and open it with Enter or A. Up and Down read
  its ten photos in the game's official photo-number order, following episode
  progression rather than the journal's page layout. Each says whether it is
  collected, describes the image currently
  displayed, and ends with its position. Uncollected slots describe their
  previews, not the finished photographs. Left and Right change episode.
  English descriptions cover all 50 photo slots and both image versions across
  the five episodes. Home rereads the current photo; F1 gives contextual help
  (hold the left stick and press D-pad up on a controller). The reader has been
  tested in game. Within the same area, some photos can be taken in another
  order; the numbers stay consistent with the game's photo achievements.
- **Places** still has nothing to read.

On the keyboard the game uses Escape both for Back and for the pause menu, so
leaving a page with Escape can open the pause menu instead; B on a controller
always goes back.

The pause menu, its settings and its confirmations read the same way.

### Keyboard bindings

Open **Settings > Game Settings > Edit keybindings**. Each of the 12 actions has
a primary and a secondary slot. The mod reads the action, slot and current key.

| Key | Action |
|---|---|
| W / S | Previous / next action; wraps, keeping the selected binding column (hold to repeat) |
| A / D | Select the current action's primary / secondary binding |
| Arrow keys | Native spatial navigation, which can skip cells |
| Enter | Start assigning the highlighted binding; then press the replacement key |
| Home | Read the current binding, outside capture |
| F1 | Editor help, outside capture |
| Escape | Save and return, **only outside capture** |

**Choose your replacement before pressing Enter. During capture, Escape assigns
Escape; it does not cancel.** Mod shortcuts are suspended while the editor waits
for a key. Some keys may be ignored by the native picker; F1 was not accepted in
testing. Choose another key if capture stays open.

An occupied key swaps with its existing binding. The mod announces the other
affected action and its new key. Leaving the editor saves changes; there is no
separate Apply button.

Quick Undo defaults to **left Ctrl in the primary slot and right Ctrl in the
secondary slot**. Change both if you want neither Ctrl key to activate it. U and I
worked as distinct replacement keys in testing; you can choose others. These
settings change the game's keyboard/mouse bindings, not the mod's fixed shortcuts
or controller buttons. Avoid assigning game actions to mod shortcuts unless you
want both actions on the same key.

Page Up/Down no longer browse this editor. Native arrow behavior is unchanged.
Cancellation, clearing a binding, reset-button accessibility and persistence
across a complete game restart have not been verified. Both changed Ctrl slots
were written to the isolated test profile's saved configuration.

Coverage outside the screens described here is incomplete, including other
Extras screens. The Choices screen is covered below.


### The Choices screen

Extras > Choices (and the screen after an episode) compares your choices with
everyone else's. On opening, and whenever the episode, the page or the stats
change, the mod says where you are ("Chrysalis, Major choices, World stats"),
then the first decision.

| Keyboard | Controller | Action |
|---|---|---|
| Up / Down | D-pad up / down | Previous / next decision, with its outcomes and percentages |
| Left / Right | as in the game | Major / minor choices |
| Space | Y | Switch between World and Friends stats |
| Home | | Read the current decision again |

Each outcome is read with the percentage the game shows and "your choice" for
the one you picked. In Episode 4, the reader then describes the picture
beside that decision. The same picture appears for every outcome.
While the loading symbol is visible, the reader waits for the results.
Press **Home** during that wait to check whether the page is ready.
Friends stats come from Steam friends who have played. With none, every
outcome reads 0 percent.

### Rewinding

Automatic control-loss and control-return cues stay quiet during rewinding,
including the return to normal play. Later cutscenes still use those cues normally.

The two rewind sounds from the original mod follow the game's last-action mark:

- A short double tick means you are approaching the starting last-action mark.
- A descending sound means you have reached or crossed it.

Each sound plays at most once per rewind. The starting mark remains the target
even if the game moves its marker to an earlier action. Use **F2**, or hold
left-stick click and press D-pad left, to hear and identify the sounds.

These cues do not stop rewinding, name the action, or guarantee that a particular
conversation has been preserved. There is no continuous progress tone or new
gauge readout. Missing marks and hidden gauges are silent, and very fast operations
can occur between samples: silence is not confirmation that an action is safe.

## Known limitations

- Autowalk can fail around obstacles or in places the story has not opened.
  The room filter can miss connections; F4 exposes the full nearby scanner list.
- Places in the journal are not narrated. Character selection can
  skip grid entries; open a profile and use Left and Right as described above.
- English visual descriptions cover extracted close-up artwork for Episodes 1–4.
  Some in-game views may still be missing. The journal's collectible
  photos have separate descriptions for all five episodes.
  There is no full rewind-history reader; ordinary rewind controls still work.
- Controller names use Xbox/XInput button labels. Other controller layouts have
  not been verified.
- Coverage in later episodes is not yet fully tested. Please report inaccessible
  sequences rather than assuming every puzzle or timed event is supported.

## Speech and braille

Announcements go through Prism from inside the game, using NVDA, JAWS or another
running screen reader, with Windows speech as the fallback. Braille is sent to
the reader's braille display where it supports one. Text is spoken literally.
Screen-reader calls run on their own thread to avoid blocking the game while
speech is being delivered.

## Development launcher

**For source developers only; not included in the tester ZIP.** This loads a test scene directly in a
throwaway copy of your saves.

Close the remaster, then run `Start-NavigationPrototype.cmd`. Choose the house
or the junkyard with the arrow keys, optionally check **Run the short navigation
test**, then choose **Start isolated test**. Steam must be available.

Each launch copies your current saves and settings into a fresh throwaway profile
under `artifacts/`, and checks afterward that your real saves are unchanged.
Keep the launcher window open while playing; it runs those checks, and it speaks
announcements itself only if the in-game speech module failed to load.

| Key | Action |
| --- | --- |
| Home | Repeat the last announcement. |
| F8 | Cancel the pending or running navigation test. |
| F10 | Return to the main menu through the game's own function. |

After the **Main menu** announcement, use Alt+F4 to exit. Closing directly from
a loaded scene can trigger the game's existing shutdown crash; returning to the
menu first avoids it. That is a workaround, not a fix.

## For source developers: building and deploying

Requirements: Visual Studio 2022 (C++ build tools), CMake 3.24 or later, Python 3.

```
cmake -S native -B artifacts/build-native -G "Visual Studio 17 2022" -A x64
cmake --build artifacts/build-native --config Release
artifacts\build-native\Release\speech_smoke.exe --quiet
python scripts\generate_rewind_cues.py
python scripts\deploy_probe.py
```

The smoke test checks Prism's backends and literal SAPI text without speaking.
Deployment copies `src/` and both native DLLs into the game's UE4SS Mods folder.
It requires the game to be closed, verifies every installed file's hash before
replacing it, and removes installed modules whose source was renamed or deleted.
All eight cue WAVs and the required bundled movie-description tracks must be
present; missing or invalid inputs stop deployment before installed files or the
test-session request are changed. Previously installed sounds and tracks are never
silently treated as obsolete. In a worktree, pass `--inputs-root` with the primary
checkout holding the built DLLs and audio; deployment still uses the primary
checkout's installation manifest and operator lock.

### Packaging a tester build

`scripts/package_release.py` creates a full **fresh-install** tester ZIP without
touching the installed game or launching it. It uses the built Release DLLs, the
pinned upstream UE4SS ZIP, the six existing processed WAVs, the two synthesized
rewind WAVs, and the pinned Prism source archive. Generate the rewind defaults with
`python scripts/generate_rewind_cues.py`; this touches only those two files under
`assets/audio`, not the other cues. Packaging does not generate sounds or compile
native code. The local
defaults match the paths used by the build and deployment tools above; individual
input paths can be overridden (see `--help`). For worktrees, `--inputs-root` can
point to the checkout holding these inputs.

Pandoc is required for packaging, not for playing. The script finds it on PATH or
in the normal Windows installation folders; `--pandoc` selects another location.
It generates accessible HTML from the Markdown, validates table headers and links,
and packages licences and the required Prism source alongside the mod.
The first preflight also downloads the checksum-locked public dependency notices
into `artifacts/release-notice-cache/`; later runs reuse that cache. A missing or
changed notice input stops packaging rather than silently omitting it.

After reviewing this README and confirming the release inputs, check them first,
then create the archive:

```powershell
python scripts/package_release.py --version test-2026-11-11 --preflight
python scripts/package_release.py --version test-2026-11-11
```

Use a new version label for a subsequent build. Packaging requires a clean source
tree and refuses to overwrite an existing archive. Output goes to
`artifacts/releases/` by default. `package-manifest.json` records the source commit,
input binary hashes and every supplied file; the adjacent verification report gives
the final ZIP's hash. No local installation manifest, saves, logs, raw PCM, debug
symbols, development probes or game assets are copied. A failed archive remains
marked `.partial`, never as a ready-to-share ZIP.

Offline packaging checks, including deliberately malformed inputs:

```powershell
python tests/test_release_package.py
```

## Localisation and key names

The game translates its own labels. The mod's English text lives in
`ue4ss/Mods/LISRemasteredAccess/Scripts/lang/en/`. The `interface/` folder
groups announcements by feature. Folders `scenes/episode1/` through
`scenes/episode4/` group scene descriptions by location. Edit the text
in those files. The adjacent `lang/en.lua` indexes them.

Contributors can find the language authoring guide at `descriptions/languages.md`
in the source checkout; it is not included in this tester package. It explains
how to create a complete or partial translation. Keep string keys and
`{placeholders}` unchanged. The mod follows the game's language setting: it
chooses an exact language catalogue, its base language if unavailable, or English.
Missing keys in the chosen catalogue fall back to English. A key missing even
from English is spoken as a marked placeholder and logged, never guessed.
This file organisation does not enable other languages for English-only scene
narration; those descriptions still need language-specific playback verification.

Key names in announcements are filled in when spoken, for the input device the
game says is in use: a connected but unused controller still gives keyboard
names. The controller bindings are listed in the scanner and reader sections above.

Offline tests for this logic, which need no game:

```
artifacts\lua-5.4.7\lua54.exe tests\lua\run.lua
artifacts\lua-5.4.7\lua54.exe tests\lua\uncached_choices.lua
artifacts\lua-5.4.7\lua54.exe tests\lua\choice_startup.lua
```

The installation is pinned to Steam build 11330282 and experimental UE4SS
3.0.1-1181-g83330635, with a measured virtual-table correction in
`compatibility/VTableLayout.ini`. The speech module links against that exact
loader's exported functions. The separate `lisr_reflection.dll`, built by default
and included by deployment, reads dialogue properties through that same pinned
loader. It rejects other loader binaries; the existing reader remains the fallback
if the helper cannot load or read a view. Compatibility with other loader versions
has not been established. It is not a general installer. The loader's
UE4SS-settings.ini has every optional hook off except HookEngineTick,
HookProcessInternal, HookProcessLocalScriptFunction and
HookUObjectProcessEvent; the last three let the mod listen to the game's own
scripts, which the dialogue choice reader needs. HookLoadMap must stay off.

For a developer installation with its local installation manifest, close the game
and run `scripts/rollback_ue4ss.ps1`. It checks hashes before changing anything and
never restores old saves. Tester-package removal is described at the top of this guide.

## Layout

In a source checkout, developer instructions start at `descriptions/README.md`.
That source-only guide covers authoring and verification for all description
categories; it is not included in the tester package.

- `src/`: the Lua side, installed as the UE4SS mod `LISRemasteredAccess`.
  - `main.lua`: entry point. `core/`: speech, localisation, key names.
  - `lang/`: announcement catalogs. `nav/`: autowalk and door-aware routing.
  - `dev/`: read-only development probes, not player features.
- `tests/lua/`: offline tests for game-independent logic.
- `native/`: the C++ speech/braille and dialogue-property modules. `third_party/ue4ss/` holds the
  loader's Lua headers at the pinned commit, with their licences and hashes.
  `third_party/reflection-source.json` records the additional public declarations
  and pinned fmt headers; their MIT notice is in `third_party/LICENSE-fmt`.
- `scripts/`: launcher, deployment, test runner, rollback and log tools.
- `NAVIGATION_FEASIBILITY.md`: the evidence behind choosing the remaster.
- `CHANGELOG.md`: player-facing changes.

Private game data, test profiles, logs, downloaded tools and build output live
in `artifacts/` and are excluded from Git and tester packages.
