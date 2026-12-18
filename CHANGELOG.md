# Changelog

Player-facing changes, newest first.

## In development — 2026-12-18

- Added English descriptions for Episode 4 scenes, alternate outcomes, reply prompts and all six story movies. After a rewind, narration follows the current outcome.
- Added descriptions for Episode 4 rooms, objects, close-ups and code-entry screens. Home or D-pad up repeats the current board layout and clue. The final board's party flyer is available to inspect.
- The Episodes screen describes the cover of Dark Room. Restart and Collectible Mode describe the selected chapter photo.
- The Choices pages for Dark Room describe the photograph beside each major and minor decision after reading the results.
- The scanner follows Max between the different areas of the pool party and includes the bunker keypad from the corridor. It cancels pending camera turns when the level changes.
- After meeting Frank, the scanner can guide Max to the beach exit for the current outcome.
- On the night visit to the junkyard, the scanner lists the hideout and the path to the grave. Home repeats the surroundings, including the writing inside the hideout.
- Text message alerts, objective reminders and automatic interaction prompts now give descriptions time to finish. Offscreen conversations in the boys' dorm no longer block the reader after Max walks away.

## In development — 2026-12-16

- Changed how the mod reads the HUD to reduce crash risk after repeated rewinds. Rewinding clears the board cursor. Nathan's eight-digit keypad now reads just the selected digit as you edit.

- Added keyboard and controller support for the Episode 4 investigation board. Page Up and Page Down browse clues. D-pad left and right move the camera to each clue so you can use the game's face buttons. D-pad up repeats the clue.
- Added English descriptions for 75 board images, including Nathan's messages, David's surveillance photos and Frank's ledger.

## In development — 2026-12-12

- Added Episode 3 descriptions for the diner graffiti, upstairs poster, pool dummy, snow globe and other objects. Home also describes doors, switches and hiding places. Looking at the science lab skeleton now leaves the automatic description to the timed scene.
- Added Episode 3 descriptions for Chloe's drawers, more dorm slates, the science lab, pool goals, garden birds and objects in Frank's RV. Opening the blue desk drawer triggers its description.

## In development — 2026-12-05

- Added English descriptions for Episode 3 world objects, including the dorm slates, pool graffiti, breakfast choices and objects inside Frank’s RV. Look plays the description after dialogue. Home or D-pad up reads it again.

## In development — 2026-12-03

- Added English descriptions for Episode 3 movies, scenes, room settings and dialogue choices, including the pool conversation, the diner investigation and the childhood photograph. Added visual descriptions for all 136 Episode 3 close-up images, including Rachel’s photographs and letters.
- Episode 2 room descriptions now repeat on the first Home scanner read in a room, matching Episode 1. Later reads and object cycling stay brief.

## In development — 2026-12-02

- “Way to” room entries now walk toward an available interactable in the destination room using normal object navigation, rather than requiring their saved custom route. They never activate the object and still check that Max reached the room. Rooms with no suitable interactable retain the existing doorway route.

## In development — 2026-11-30

- Unchanged visual descriptions no longer repeat after every set of dialogue answers. Changed descriptions still speak, and descriptions return for a later conversation after free movement or a location change.
- Corrected Juliet's hallway choice description: Juliet is waiting for Max's response, not the other way round.

## In development — 2026-11-28

- Corrected three Episode 2 journal photo descriptions: the locked rabbit sketch no longer claims to show a bird, Chloe lies on a rusty car hood rather than a couch, and the doe's photograph now makes clear that the clearing appears empty.

## In development — 2026-11-25

- Added English scene, room and choice descriptions for Episode 2, including both diner demonstrations, the railroad rescue, the rooftop outcomes and the eclipse endings. Camera Looks wait for Max's comments to finish. The classroom window scene and Chloe's junkyard photograph now describe David photographing Kate and Chloe posing on a rusty car hood.

  Written details include the actual video address on the bathroom mirror, Max's warning and hideout graffiti, both inscriptions when her room is vandalized, and Chloe's complete text messages in the ending. The ending also identifies Joyce and David's location outside Chloe's house.

## In development — 2026-11-24

- Clarified the Episode 1 description when Max takes the printout in Victoria's room.

## In development — 2026-11-23

- Added English descriptions for Episode 2 world objects. Use Look to hear them
  after dialogue, or select an object and press Home or D-pad up to reread it.
- Added English descriptions for Episode 2 close-ups, including Kate's two
  marked Bible passages and the items Chloe asks Max to remember at the diner.
- The dorm bathroom entrance, labelled "Showers", now stays in the scanner
  from the corridor with the room filter enabled, as well as from inside.

## Fixes in development — 2026-11-22

- Restored the anonymous description of the man and dog in Episode 1's ending
  montage, so their names are not revealed before they are introduced.
- Removed the background padlock checks that disrupted skipped replayed
  conversations before major choices, delaying their outcomes and blocking rewind.
- The garage combination reader no longer reuses old screen data when code entry
  is recreated. If digits cannot be read safely, it says they are unavailable;
  Home repeats that message instead of a guessed code. Native dial controls,
  applying the code and cancelling are unchanged.

## In development — 2026-11-22

- Expanded English descriptions for Episode 1's in-world Look interactions
  across 18 rooms and outdoor areas. Home or D-pad up can describe a selected
  object before Look; automatic and manual readouts wait for dialogue to finish.
- Descriptions now follow changes to Max's slate, the RV window, Victoria's
  appearance and photographs, the garage tool case and other changing objects,
  including after rewind. Completed Looks stay silent when loading a save.
- Corrected the RV drawing to “I'm so dirty” and the parking-lot description
  to place the dog beside the RV, rather than inside a vehicle.

## Fixes in development — 2026-11-21

- Pausing no longer discards consequence, new-fact or saving notices that were
  waiting for narration to finish. They resume once after returning; old notices
  are cleared when leaving or reloading a scene.
- Restored the first rewind's blood-reversal description. David's departure in
  the blame-Chloe branch is now described in a later dialogue gap, rather than
  speaking over Max immediately after the door slams.
- Deployment now refuses incomplete cue-sound or bundled-description inputs
  before changing the installation, rather than silently removing those features.

## In development ? 2026-11-21

- Added English scene descriptions throughout Episode 1, from the first
  nightmare to the snowfall montage. They cover story scenes, alternate
  decisions, optional conversations and all six Moments of Calm.
- On the first explicit scanner readout in a location, Home or D-pad up also
  describes the surroundings. Some optional objects have a visual description
  here so players can hear it before choosing Look.
- Protected Max's English lines with timed cue cutoffs. The couch and swing
  leave the childhood conversation free and describe the repeating shots
  if the player stays seated.

## In development — 2026-11-18

- Added a candidate automatic description track for each of Episode 1's two
  pre-rendered story movies, including the ending montage. Home or D-pad up
  rereads the latest description. Custom SRT overrides can replace or disable
  individual tracks. The first movie's descriptions and keyboard rereading have
  been exercised, including normal story-driven completion; ending-montage
  playback has also been player-tested. Ending descriptions identify Wells and
  Nathan and clarify details such as David's camera repair and Victoria discarding
  Rachel's poster. The teaser and in-engine cutscenes are not covered.

## In development — 2026-11-15

- Control-loss and control-return sounds no longer compete with rewinding. The
  original mod's double-tick approach cue and descending reached/crossed cue
  follow the starting last-action mark, and both are in the sound-preview cycle.
  Rewinding itself is unchanged: no automatic stop or continuous tone.

## In development — 2026-11-14

- Added a reader for the first-run privacy/terms dialog: its greeting, checkbox
  states and whether OK is available. Changed states are announced without
  repeating the entire dialog; Home rereads everything and F1 gives contextual
  help. The native Enter/Space/A confirmation sequence is unchanged, and keyboard
  1/2 opens the Terms/Privacy links, matching controller X/Y. Nothing is accepted
  automatically. The keyboard consent flow and both browser links have been
  verified in-game; the alternate in-game legal-text viewer is not yet narrated.
- Added narration for startup text notices and the episode-opening “Life Is
  Strange is a story based game…” message. Notices use the game's displayed,
  localized text, wait for it to become visible, and are read once per appearance.
  Startup notices and the title prompt queue rather than cutting each other off;
  normal menu navigation and deliberate rereads still interrupt. Native screen
  timing is unchanged. Startup notices and the episode-opening message have
  been verified in-game.
- Journal paragraphs follow the game's left and right pages rather than a
  guessed dividing line. Indented text such as “Or what I call REVENGE.” now
  stays with the preceding paragraph instead of being read after the opposite
  page. This also keeps the order stable when only part of a spread is shown.

## In development — 2026-11-13

- Restored dialogue cleanup after a choice is made or its view closes. Leftover
  diagnostic calls could interrupt that cleanup and leave old answers available.
  This fixes the logged cleanup errors; the separately reported mid-dialogue
  native crash is still under investigation.
- The journal's Photos tab now reads each episode's ten photo slots, including
  collected status, the displayed image and position. All five episodes have
  separate English descriptions for previews and collected photographs; an
  uncollected preview never borrows the finished photo's description. Home
  rereads the current photo, and F1 provides contextual controls. Controller
  help chords no longer also move the journal reading cursor. The reader has
  been tested in game. Browsing now follows the game's official photo numbers
  through each episode rather than the journal layout: for example, Episode 1's
  final photo is now tenth instead of fifth. Collection status and descriptions
  remain attached to the same photos.
- Expanded English close-up descriptions from eleven images to 105 distinct
  images across the Episode 1 school, campus, dormitories, Chloe's house and
  cliff. Each new caption was checked against its original artwork, with an
  independent review. Photos, posters, documents, screens and maps now have
  much broader coverage. This covers the extracted artwork, not a claim that
  every close-up has been tested in play; cutscenes remain outside this work.
  A broad sample across the dorms, campus, Chloe's house and cliff has been
  playtested successfully, including pictures with multiple pages.
- The keyboard binding editor now reads actions, primary/secondary slots and
  current keys. W/S move between actions, keeping the selected column; A/D select
  primary/secondary. This replaces Page Up/Page Down in the editor and leaves
  the native arrows alone. Enter uses the game's own key capture;
  conflicting bindings are announced when they swap. Quick Undo's two Ctrl
  bindings can be changed separately. Escape assigns Escape during capture,
  rather than cancelling; outside capture it leaves the editor and saves.
  Reset controls, clearing, cancellation and restart persistence remain unverified.

## In development — 2026-11-12

- Fixed a scanner regression that revealed Max's desk items before looking at
  the photo and the junkyard shooting targets before their turn. Each aiming
  phase now lists only its own four targets. The truck and lamp protections
  against objects disappearing from the list remain in place.
- Close-ups read their available visual description first and say **Has text
  version** when applicable. Enter/A opens the game's Read mode and reads its
  text; returning to picture mode restores the description. Textless pictures
  keep their automatic descriptions. F5 is no longer used.
- Home and D-pad up now reread the current close-up mode, rather than falling
  back to whichever announcement happened last. Ctrl+Home and the controller
  repeat chord still repeat the last announcement. Control instructions remain
  in F1 help rather than automatic opening speech.
- Initial description coverage included eleven English Episode 1 images.
  Uncovered pictures are reported explicitly. Automatic descriptions work with
  either input device. Left/right retain page changing, and Up outside the viewer
  keeps its existing scanner readout. The initial Read-mode interaction was
  tested in game; broader coverage followed on 13 November.

## 2026-11-11

- Fixed dialogue choices sometimes going silent, particularly after speaking to
  someone again. Choices and their keyboard or controller buttons now remain
  readable across repeated conversations. Home still repeats the current choices.
  Keyboard selection checks the current answers again before choosing, so an answer
  from an earlier screen cannot be selected accidentally. Tested with both input
  methods through repeated conversations with Daniel and Brooke.

## 2026-11-10

- The room filter no longer hides other entrances just because a door to that
  room is listed. In Chloe's house, the garage's eastern entrance stays available
  while the hall door is locked. Autowalk follows the chosen entrance rather than
  switching back to the hall, and ordinary door interactions remain listed.
  Ways refresh after movement or within a few seconds. Arrival at a room way
  checks the actual room, not merely proximity to its doorway. The garage entry,
  return and previously failing near-hall position were verified in game.

## 2026-11-09

- The garage combination lock now reads the displayed code, selected wheel and
  digit changes. Home reads the full code and selection. Use the game's A/D to
  choose a wheel, W/S to change it, Enter to submit and Escape to cancel.
  Reopening announces the fresh digits; closing returns Home to its usual
  behavior. The solution, normal code checks and crowbar alternative are unchanged.
  Control instructions are available through F1 or the controller help command,
  not read automatically on opening. Help describes keyboard or controller
  controls according to the active device.
  The digit announcement caused by the controller help gesture no longer cuts
  help short. The game still receives Up and may change the digit; the reader
  retains that value, and ordinary edits speak again after Up is released.
  Keyboard operation was tested; mouse/controller operation and successful puzzle
  completion have not yet been verified with the reader.

## 2026-11-04

### In play
- Places and doors are named in the game's own words: "parking lot" and "RV"
  at the diner, "Chloe's truck", "Bathroom door", "Science room door" and
  "Art class door". Places in Episodes 4 and 5, such as the dark room and the
  old barn, have names too instead of run-together level names.
- Focusing a photo (end of Episode 3, and later episodes): the game's
  instructions are read, and each of the two controls has its own tick, a
  wooden click on the left for A and D and a metallic tick on the right for
  the mouse buttons, that speeds up as its picture sharpens. The ticks fall
  silent once the photo locks.
- Autowalk reaches exits it used to stop short of, such as "Leave Chloe's
  House": stopping anywhere the exit's prompt is available counts as arriving.
- Objects no longer drop off the scanner and come back as you move around,
  and objects whose action only appears while the camera points at them, such
  as the diner truck and the broken lamp outside the dorms, stay listed so you
  can use F to face them.
- For an object you can't get within range of at all, autowalk says so, takes
  you as close as you can get, and says how far away it still is.
- Standing on a doorstep no longer switches the list to the room inside; it
  changes once you are properly through.
- Autowalk to an object stops as soon as you are within the distance the game
  lets you use it from. For the truck in the diner parking lot, whose photo can
  be taken from over 20 metres away, that is where it takes you, and it says
  the truck "is within interaction range".
- Inside the diner, the scanner no longer adds a "Way to" the parking lot next
  to the diner door that already leads there.
- The bird you scare out of the living room window is listed in the garden,
  where it lands, instead of staying on the living-room list.
- The mod no longer scans every piece of on-screen text to find scene prompts
  such as "Leave The Swimming Pool"; it reads the one screen they appear on.
  The old scan was the likely cause of crashes when a conversation was
  skipped, and the whole diner sequence has since played without one.

## 2026-11-03

### In play
- Room filtering knows which room you are in from the floor you stand on, so
  the list changes as you cross a doorway rather than a few steps later. A
  room's list shows only the doors out of it: no more doors from other rooms,
  and the door you came in by is still there, such as the sliding door back
  from the garden.
- Rooms you walk into through an open doorway are listed too, as "Way to the
  bathroom" and so on; before, Chloe's upstairs bathroom could not be found.
- F4 (or hold the left stick and click the right stick) switches room
  filtering off and back on, in case it hides a room you need. The first
  scanner readout in each room says how many objects there are in all when
  some are hidden, so you know when F4 would show more.
- The pool in Episode 3: getting past the guard. The scanner leads you to the
  hall door, and its "Leave The Swimming Pool" prompt is announced with its
  key. By default the guard can't see you during his patrol. To hide from him
  yourself, press F3 (or hold the left stick and press D-pad down): a sound
  warns you a few seconds before he would see you, and "Hiding spot" in the
  scanner leads somewhere he won't look.
- The F2 sound preview includes the two new sounds, "spotted" and "hidden".
- Prompts a scene shows on screen, such as "Leave The Swimming Pool", are read
  with their key.
- Autowalk no longer gives up at the first corner it catches on: it says
  "Trying again." and carries on from where Max stopped, as long as she keeps
  moving. Only when she makes no progress does it say something is blocking
  the way.

## 2026-10-31

### In play
- Autowalk stops and says "Arrived" as soon as the object's prompt comes
  up, instead of walking on to its standing point.
- Facing a person who still does not react (Chloe at the pool) now turns
  Max to face them as well, which is what brings their prompt up.
- Facing an object close by (F) keeps turning until the camera is on it,
  instead of giving up part way.
- An object's pop-up no longer lists the same action several times ("Speak"
  six times on Chloe at the pool).
- Indoors, the scanner lists only the room you are in plus its doors and
  exits, and says the room's name when you enter another. Doors are named for
  where they lead ("Science lab door").
- Autowalk no longer walks into shut doors that have no named doorway, such
  as the locker-room doors at the pool: it says there is no route instead.
- Getting into the principal's office (Episode 3): the scanner has an entry
  "Other side of the principal's door" that walks Max through the blown door,
  and after the rewind the mod says "You can unlock the door now." when the
  door can be opened from the inside.

## 2026-10-29

### In play
- Autowalk reaches exits whose route stops just short of their centre, such as
  "Go To The Main Campus" outside the dorms in Episode 3.
- The game's save icon is announced: "Saving."
- Autowalk no longer refuses routes through open doorways that have a door
  standing in them, such as Dana's room in Episode 3.
- Autowalk to an object you can already use says "<object> is within reach."
  instead of looking for a route.
- Autowalk says "Arrived" when Max stops right against the object, instead of
  "Something is blocking the way".
- "Major choice" is said only for the game's real major choices, the ones with
  their own music. Small choices such as the jukebox tune, telling Chloe where
  to aim, and the railtracks wires are now read as ordinary choices.
- Helping Chloe aim at the first two bottles: right after she fires, the mod
  says where her shot went, so you can work out where to tell her to aim.
- Helping Chloe shoot in the junkyard: when you choose what she shoots, the
  scanner lists just the targets, and F turns the camera to the one you pick,
  so the keyboard works there too.

## 2026-10-28

### Menus
- The Choices screen (Extras > Choices, and after an episode) is read. Up and
  Down go through the decisions one at a time, each with its outcomes, the
  percentages shown and which one was yours. Space switches between World and
  Friends stats (Y on a controller); Left and Right switch between major and
  minor choices as before.

### In play
- Dialogue choices are read reliably and no longer crash the game. The old
  reader could crash during conversations and sometimes missed answer lists;
  the new one reads each list once, when all its answers are shown. Home now
  repeats the answers too.
- Max's thoughts no longer cut off what is being read, such as a list of
  answers; they are read straight after it.
- The butterfly and new-fact icons are announced: "This action will have
  consequences." and "You learned something useful."
- Object prompts are read even when the game is holding Max, such as the alarm
  at the start of Episode 2: "Cell Phone. 1, Snooze." The number keys work
  there too.
- The cliff nightmare at the end of Episode 1 can be played through. The
  scanner offers one entry, "Guide", which always points at the next step along
  the doe's route; walk to it with Shift+Home and it carries on from step to
  step. It warns you about each hazard, waits with you in the shelter while the
  logs roll past, and tells you when to rewind and when to let go at the
  lighthouse.
- Starting autowalk with Shift+Home says "Walking to" again. It had gone silent
  for every walk.

## 2026-10-27

### In play
- New text messages are announced as they arrive: "New message from Victoria."
  Read them in the journal's Messages tab.
- Prompts to stop an activity are read in full with their key, for example
  "Stop Playing, Space" (B on a controller), instead of just "Space".
- Max's thoughts and objectives are read when they change, for example "I need
  to get Victoria out of my way".
- Exit prompts are read when you walk into an exit, with the key to press:
  "Leave The Girls' Dormitories, Space" on the keyboard, or A on a controller.
- Autowalk works where the game has no walking paths of its own, such as most
  of the Dormitories lawn, where it used to say "No route" to the water pump,
  Samuel and others. It now finds its own way around obstacles; if that takes a
  moment you hear "Finding a way to Water Pump." It still says "No route" when
  the story hasn't opened the way yet.

## 2026-10-26

### In play
- The journal is read. On each tab you hear its name and the first item; Up and
  Down (the D-pad on a controller) read one item at a time, with "First item."
  and "Last item." at the ends; holding repeats. The diary reads one paragraph
  at a time in reading order, then the current objective, with the page number
  when you change page. Character profiles read their paragraphs in order.
  Messages read each contact with any unread count; a conversation starts at the
  latest message, and new messages are announced as they arrive.
- Known limit: the character picker and the photo episodes move around a grid
  the way the game does, which can skip people. Opening any profile and using
  Left and Right to go through the others reaches everyone.
- Letters, posters, notice boards and other close-ups are read when you look at
  them, using the game's own text version. Things without one, such as photos,
  say "No text version." Ctrl+Home repeats it.
- The controller's repeat, help and sound preview (hold the left-stick click)
  now also work while the game has control, for example in a close-up.
- Holding Page Down or Page Up on the keyboard now repeats, as it already did
  on the D-pad.
- Fixed: the game could crash during conversations, a few seconds after the
  answers on screen changed. If the answers ever stop being read, the next set
  is read as usual.
- Fixed: starting autowalk on the Main Campus crashed the game.
- Exits are on the scanner, for example "Go To The Main Campus, exit" in the
  corridor after the principal. Walk there with Shift+Home and use the game's
  interact key to leave.
- The scanner no longer lists things the story hasn't made available yet: the
  bathroom butterfly, cart and hammer, the students before they arrive, and the
  classroom desk items before you look at the photo. They appear when the game
  makes them available.
- Number keys now work on every object the face buttons do; the classroom door
  opens with 1.
- Fixed: a comma could be read after a sentence in dialogue choices ("I feel
  sick., B").
- Dialogue choices are read when they appear, with the key for each answer:
  numbers on the keyboard, the face buttons on a controller. Press the number to
  answer. Major choices are announced as such.
- The sound for getting control back is now the control-loss sound played
  backwards.
- Tutorial prompts are read when they appear, and Ctrl+Home repeats them. The
  classroom prompts about dragging the mouse to look at the photo or take a
  selfie now describe the mod's keys instead. On a controller, prompts name the
  stick, trigger or bumper the game shows as a picture.

## 2026-10-25

### In play
- Facing: F (or the left-stick click) turns toward the selected object and
  corrects its aim until the game focuses it.
- Interactions: whenever the game focuses an object you hear its name and its
  actions, for example "Journal. 1, Look, 2, Read." Press 1 to 4 to use them, or
  the face buttons on a controller, which are named instead of numbers.
- F1 (hold the left-stick click and press D-pad up) gives help with the mod's
  keys for the device you are using.
- F2 (hold the left-stick click and press D-pad left) plays the next sound cue
  and says what it means.
- Fixed: the game could crash at random while the mod was running.
- Autowalk: Shift+Home (or D-pad down) walks to the selected object, going around
  closed doors, and says when you arrive. Moving yourself or pressing it again
  stops it. In the opening nightmare it takes you to the lighthouse.
- Soft tones play when a cutscene takes control and when you get it back. The
  scanner and autowalk wait while the game has control.
- Fixed: the game could crash during cutscenes.
- New scanner: Page Up and Page Down (or D-pad left and right) select objects you
  can interact with, nearest first, with distance, direction and height, for
  example "Mail, 1.5 metres, ahead, 3 of 38". In the opening nightmare it lists
  the lighthouse. Home (or D-pad up) describes the selected object again.
- Ctrl+Home repeats the last announcement (on a controller, hold the left-stick
  click and press D-pad right). Home now describes in play and still rereads
  menus.

### Menus
- The pause menu is narrated: its options, its settings screens and its
  confirmations, such as "All unsaved progress will be lost. Do you still want to
  exit? Enter to confirm, Escape to cancel".
- The arrow keys now move through menus like W, A, S and D. Before, they did
  nothing there.
- The Episodes screen reads the episode and the highlighted option, for example
  "Episode 2: Out of Time, Continue", and announces the new episode as you switch.
  It no longer wrongly says "Click To Start" when opened. Locked episodes say why,
  for example "Finish Previous Episode to Play".
- The chapter list (through Collectible Mode) reads the selected chapter and the
  number of photos collected there.
- The mod is now active on every normal Steam launch. Before, it only ran in
  development test sessions, so a normal launch gave the unmodded game.
- The title screen says "Click To Start" once the game accepts a key, and the
  main menu reads the highlighted option as you move with W and S.
- Settings read each row's name and current value, for example "Vsync, On" or
  "Master, 80 percent". They previously read as "Unlabelled option". Changing a
  value with A and D reads only the new value.
- The gamma screen (Enter on Gamma) reads the game's instruction, naming the
  stick on a controller, and the current level.
- Saved games read each slot's name, episode, chapter and date, or "New game".
- Confirmation dialogs, such as Exit and Apply Settings, read their question
  and how to answer: "Enter to confirm, Escape to cancel", or A and B on a
  controller. The Apply countdown is spoken once instead of every second.
- Home rereads what is on screen now, so it gives the current countdown.
- Game text no longer adds a stray comma after a full stop, and button icons in
  game text are spoken by name instead of being skipped.

### Foundation
- Speech and braille go through your screen reader (NVDA, JAWS and others),
  falling back to Windows speech.
- The mod follows the game's language for its own announcements, falling back
  to English, and names keys for the device you are using.
