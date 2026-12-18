# Episode 4 world objects and rooms

[English objects](../src/descriptions/episode4_world_objects.lua) ·
[Settings](../src/descriptions/episode4_rooms.lua) ·
[Picture and board coverage](episode4-pictures.md) ·
[Timed scenes](../src/cutscenes/episode4.lua)

The scanner's Home command describes the selected object and adds the setting
on the first read in a room. Automatic Look descriptions wait for speech and
timed narration to clear. A closed drawer gets an exterior description until
Max searches it. On a long beach sign, Look reads the main warning and Home
includes the smaller print.

## Coverage in story order

The counts are placed interaction actors and facts watched per world by the
[world reader](../src/descriptions/world_looks.lua). They include alternate
outcomes. A character, letter or door can have a Home description even when
dialogue, a picture page or the next room supplies the automatic readout.

| Location and footage | Actors | Facts | What changes |
| --- | ---: | ---: | --- |
| [1A, beach](https://www.youtube.com/watch?v=seZ_piNcAy0&t=130s) | 1 | 1 | Max walks with blond Chloe in her wheelchair above the stranded whales. |
| [2D, converted garage at night](https://www.youtube.com/watch?v=seZ_piNcAy0&t=506s) | 26 | 24 | Bedside controls, the lift, mementos and the search for the DVD. The tissue scene has its own timing. |
| [2B, morning downstairs](https://www.youtube.com/watch?v=seZ_piNcAy0&t=1308s) | 43 | 31 | The bedroom, William's paperwork and the [yard](https://www.youtube.com/watch?v=GokpCGQv0sM&t=1228s) without the swing. Max takes the family album. |
| [2A, upstairs](https://www.youtube.com/watch?v=seZ_piNcAy0&t=2330s) | 26 | 21 | The light switch, distinct bathroom cabinets, childhood height marks, packed room and Joyce by the bed. |
| [3A, upstairs again](https://www.youtube.com/watch?v=seZ_piNcAy0&t=3934s) | 25 | 19 | The restored bedroom, childhood drawing under the clues, snow doe outcomes, stereo, shower, blue jay and opening window. |
| [3B, downstairs and garage](https://www.youtube.com/watch?v=seZ_piNcAy0&t=4394s) | 35 | 36 | Missing butterfly, clock, dead birds and covered or exposed nest. David's presence changes the garage. The [fuse diversion](https://www.youtube.com/watch?v=B0rq-OWBc0k), attempts to take the keys, crowbar and three opening methods precede the timed file discovery. |
| [3E, hospital](https://www.youtube.com/watch?v=seZ_piNcAy0&t=5536s) | 10 | 5 | If Kate survived, she sits by the window drawing. Her cards, balloons, books and visitors' chairs surround her. |
| [5B, courtyard](https://www.youtube.com/watch?v=seZ_piNcAy0&t=6180s) | 19 | 20 | Students, the memorial if Kate died, Samuel's squirrels and the construction permit. The fund choice changes the dates to a delay notice. |
| [5A, boys' dorm](https://www.youtube.com/watch?v=seZ_piNcAy0&t=7748s) | 42 | 26 | The door slates include both Warren inscriptions. Inside 111, scuffs on the floor, the couch before and after the search, projector, prints and music dock. |
| [4A, beach and RV](https://www.youtube.com/watch?v=seZ_piNcAy0&t=9150s) | 20 | 16 | Notices, three whale locations and the dirty window with or without Max's message. The game controls which characters remain after the confrontation. |
| [3C, investigation](https://www.youtube.com/watch?v=seZ_piNcAy0&t=10890s) | 79 | 7 | Chloe works at the desk or [withdraws to the bed](https://www.youtube.com/watch?v=DEnujWAj9-w) after Frank's death. Home previews the groups of clues before the dedicated investigation reader takes over. |
| [6A, barn and underground rooms](https://www.youtube.com/watch?v=seZ_piNcAy0&t=12450s) | 63 | 41 | Yard, floor, platform, loft, stairs, supply shelves and studio. Visible rope attachments, worn keypad digits and the electronics cupboard complement the timed searches and binder discovery. |
| [8B, pool party](https://www.youtube.com/watch?v=seZ_piNcAy0&t=14350s) | 50 | 52 | Coat check, pool, men's room and VIP section. Alyssa's fall or warning, Daniel with Brooke, Kate-dependent graffiti and the alignment of Justin with a drawn skeleton. |
| [9B, night junkyard](https://www.youtube.com/watch?v=seZ_piNcAy0&t=17216s) | 0 | 0 | The scanner follows two locations without interaction actors. Entry and Home describe the yard and hideout. The hut includes the fleeing rat after Max's reaction. Leaving a name in Episode 2 changes the painted threat. |
| Total | 439 | 299 | |

## Evidence and checks

The installed remaster's 44 Episode 4 LD maps contain 439 interaction actors
across 28 object levels. Of these, 438 have enabled actions. Nathan's jacket
is visible in the studio but has no enabled interaction. Some other targets
are gated, hidden or only used inside a widget. The 37 setting keys include
the barn elevations, the spot under the loft after a failed return,
the underground corridor and studio, the party fallback
and both versions of the hut. The maps also include scenery outside the
playable rooms, such as the garden and living room during the nighttime
bedroom visit, the closed parents' room in 3A and the rest of the upstairs
floor during the investigation. These have no independent interactions.
Sequences without free exploration establish their locations through scene
or movie narration.

The recordings include automatic room announcements for 34 of the 37
settings. The opening beach walk uses timed narration and reply shots.
At the party the scanner resolved the individual areas, so the general
pool description stayed in reserve. The hideout with Max's name was
checked against the decals, the map's visibility switch and footage.
The visit in the test profile showed the version without her name.

The 932 enabled action rows include 286 picture rows and 267 other Look rows.
Two dog actors and three whales share their respective Look facts, leaving
264 distinct non-picture Look facts. Seven open the investigation board.
The world reader watches the other 257, plus 40 Interact or Take triggers
and two state changes. Both Pompidou placements
reference the same initially hidden dog mesh. The named actor at the RV
has Max's comment. The other has a placeholder label, is attached to
Frank's spine with a large offset and has no separate speech. The two
placements share the same Look fact and the description of the dog on
the ground after the shooting. The [view beside the RV](https://www.youtube.com/watch?v=seZ_piNcAy0&t=9725s)
shows a separate pool of blood just under his collar.

In the remaster the named interaction stayed near the original dish
position at (1588, 3731, 90). Walking there took Max to empty pavement
by the rear wheel. Even at (1570, 3725, 116) the game reported no
action in reach. Facing the blood decal at (849, 3836, 48) from
(937, 3695, 115) centered the view on Pompidou. There was no Look
there either. After the fatal encounter, with interactions disabled,
the scanner now uses this view for the landmark. The ordinary Look
reader remains registered in case the game enables it.

Two distance checks in `ExitPromptManager` supply **Leave The Beach**.
These have no exit volume. When the meeting ends, the scanner checks
the current outcome before listing the destination. If Frank survives,
Chloe waits by her pickup on `FSMDummy_5` (three metre radius). The
approach stops in front of her. If he dies, `FSMDummy_7` is nearer the RV
(1.5 metre radius). The passenger door stands open. Both prompts
appeared at the expected points during play. Walking to the far exit
stopped Max in front of Chloe at (1236, 817, 116). Using Knock before
Chloe arrived at the RV steps left her interaction out of the list.
Home on the exit itself describes where she waits on either route.
Rewinding can leave the
meeting flag on without either outcome. In this case the scanner drops
the exit.

After the shooting, the game set `E4_4A_FrankDead` while the Look
condition `E4_4A_Beach_FrankDead` stayed false. Home can still describe
Frank beside the RV steps. This requires the visible model, the death
flag and the end of the meeting. It adds no Look action. If the game
offers its own Look, that interaction takes precedence. A direct walk to
Frank's position stopped against his body and blocked the next walk to
the truck. The scanner now approaches him from the nearer side.

The first turn of the camera left both landmarks partly below the
screen. Face now uses the camera's new position after each turn to
center these two views. It does not turn Max or wait for a Look prompt.
In play, four corrections took about 2.2 seconds at each stop.
The first view showed Pompidou on his side with blood under his neck.
The second showed Frank's outstretched arms and the blood beneath his
left shoulder. The scanner then guided Max around him to the passenger
door.

Of the remaining 379 actions, 198 select or deselect board items.
Another 88 lead to scenes, quiet moments or photos, 40 use
world events, 35 start conversations or speech and six lead to
code entry. The changed slate and the stereo choice have their own
readers. The beach's placeholder Speak and a duplicate Tamper in
the garage have no separate visual sequence. Eight Take and Discard
rows on `Nathanclue_0` and `NathanNote_0` have no bound props or
selection facts and reference 3A spot flags. They are absent from
the seven-clue Nathan layout in play.

The stereo uses the same trigger name in 3A and 3C. In 3A, only the
player's action gets a readout. Music can also start on its own while
Max sits down. In 3C, Play opens the [artist menu](https://www.youtube.com/watch?v=seZ_piNcAy0&t=10993s)
if Frank survived. The reply reader describes the red display.
Warren's changed slate is read once after Max writes. The lock widget describes a successful combination.
The key, crowbar and file discovery run on their own scene clocks. The
corresponding Take facts can arrive after the file opens and would repeat
the result on top of the pictures. The optional second argument in
`description(read, trigger)` identifies a fresh action. Home omits it.

Review compared the action inventory, story gates, mesh materials, sign
textures and English dialogue with the linked remaster footage and the
[episode transcript](https://life-is-strange.fandom.com/wiki/Episode_4:_Dark_Room_-_Script).
The [room selector](../src/scanner/rooms.lua) uses the floor and Max's
position for presentation. All twelve positions sampled in the party
chapter returned `E4_8B_SwimPool_LD` in the isolated profile at 00:11:52
on December 17. The door and curtain positions distinguish its four spaces.
The default scanner filter keeps the shared pool interactions and adds
the objects in Max's current section. It uses the same boundaries as the
setting description. The curtains and restroom door handle crossings.
The shared floor no longer offers the player's current section as
a separate destination. F4 still exposes objects in the other sections.
Entering the men's room can leave unloaded pool objects registered at
the world origin. The scanner drops those entries before classifying
moving objects. The two sides of the restroom door share one actor.
Walking to the deck and stall sides confirmed both Open prompts,
both door sequences, the restroom setting and Justin's photo.

On the deck, Max's thought and background voices can fill both windows
for Alyssa's fall. The completion event sets `E4_8B_AlyssaFallLoopON`.
The world description identifies what knocked her in and describes
her sitting on the edge once speech clears. Rewinding cancels a
pending read and the warning path keeps the dry, dancing pose. In
the route to the VIP desk, the reader waited through the conversation
with the girl behind the table, then described Alyssa before Max
reached Courtney. On another visit Max returned to the water's edge
and used Quick Undo. After Warn, the camera followed Alyssa dodging
the noodle. The normal standing point for Warn missed the conversation
that followed. Approaching the dancing Alyssa at (1865, -2759, 8)
brought up Look and Speak. Speak led to the two pages of replies.

The VIP exit volume is present at the start of the party. All four
Victoria endings set `E4_8B_ChloeInVIP`. The scanner waits for that
fact before listing the exit. Two arrivals showed the level button
and the volume announcing Leave The Party half a second apart, in
opposite orders. The level button now owns the announcement. During
autowalk the reader waits until arrival and checks it is still visible.

Downstairs in 3B, loading briefly put Max in the exit areas before
David's departure. The reader now lets the world settle first. The
repeat test went straight into the scene. The garage entrance also
takes control during autowalk. The scene explains the stop, so the
walking notice yields to it.

The sliding patio door stays in the scanner from the living room
and the garden. From both sides the game offers Open. The scanner
uses (1195, -321, 1) inside and (1342, -321, -16) outside. In play
the room announcement followed David's departure, both walks reached
the handle, the cues described each crossing and Look covered the
birds in the grass and the red streaks in the siding.

The connecting door to the garage uses two interactions ten centimetres apart.
On the hall side Open left the door shut and Max recognized the lock.
Walking around via the kitchen brought her into the garage. From
inside, the other Open let Max through to the hall and the direct
walk back to the garage succeeded. The two sides have distinct
scanner labels and approaches.

At the front door, the Call Chloe button
takes precedence over the exit volume. After the driveway movie the
outgoing world twice reported Look actions on untouched objects, once
on the door and once on William's box. The reader now closes that visit
when the film starts.

On the morning route in 2B, walking from the bed to the native
approach left Max short of the Open prompt. Approaching the handle
at (907, 289, 2) brought up the door action. From the other side the
original approach still works. Looking at the Eiffel Tower produced
the description after Max's line and unlocked the Paris topic.
Outside, Max looked at the bare lawn, Bongo's grave and the faded
drawing facing Chloe's downstairs window.
The alternate House interaction links to a hidden `ST_InteractOutline`
marker. Testing eight approaches with the marker included never
produced a native prompt. The normal scanner leaves that marker hidden.
The garden entry describes the blue siding and white trim. A Home
description and a Look trigger remain registered in case the game
enables it. In 3B the house itself offered Look.
From the garden, the bedroom window gave the second Look fact.
The view [straight through the glass](https://www.youtube.com/watch?v=GokpCGQv0sM&t=1276s)
shows Chloe under the red blanket. An oblique approach can show only
equipment. Inside, the first Look fact gave a hazy view of the drawing
against the fence, with the red house and white railings behind it.
The drawing is clearer [at dusk](https://www.youtube.com/watch?v=seZ_piNcAy0&t=1240s)
and has its own Look in the garden. Home and the two automatic reads
matched the direction of each view.

Upstairs in 2A, the landing can register as Chloe's bedroom while the
door is still closed. The scanner and setting reader use the angled
threshold to distinguish the two sides. Walking from the landing into
the packed room confirmed both entrance cues and the setting change.
The door's own position left Max outside Open range. Returning from the
height marks restored the landing description. The return walk from
the spool can finish farther from the door. The two approach points now
allow for the follower stopping up to 30 cm short of the target.
A repeat visit reached Open from the stairs (61, -517), from the spool
(-22, -386), from the landing again (69, -491) and from the height marks
(-12, -384).
The setting followed all four crossings.
Look at the wall gives the height marks after Max speaks. Home gives
the dated entries from `TX_Decal_HeightRulerAlt_D` in full. A delayed
Look will keep a requested full Home reading of the writing. After
the timeline changes, the [marks](https://www.youtube.com/watch?v=seZ_piNcAy0&t=4103s)
are crossed out with “DAD IS GONE” at the top. The bed descriptions
include the text above and below the [photo collage](https://www.youtube.com/watch?v=seZ_piNcAy0&t=4152s).

At the bedroom dresser Max can sway in and out of range of the album
even while standing still. The game dropped the popup for about three
seconds at a time at (1339, 612). Returning from Look first showed the
drawer, then the album. A short wait lets the camera settle before
announcing the final prompt. With the new approach at (1354, 650, -22),
Max stopped at (1337, 635). After Look, the album stayed in focus for
28 seconds until Take. The reader gave the prompt just once during
that wait. Taking the album can also show the new objective within half
a second of the description, in either order. The drawer queues behind
them. Facing an object explicitly still takes priority.
From (1197, 599) the Photo Album button at Chloe's bed played an
extra shot of Chloe watching Max go around the bed.

In the parents' room, Max examined the ashtray on the far side of the
bed. The return walk to (-152, -883, 1) stopped close enough for Open
without another step. The two door sequences played on entry and exit.

From the upstairs landing, the bathroom switch's original approach
could leave Max facing the frame of the door. From (392, -990, 2)
the game offered Switch On. Searches in the lit room revealed the
lighter and striped bottle, the bottles on the towels and the crowded
white shelves. The last search described Max taking the syringe and
closing the cabinet. In each case the new prompt queued after the
description.

In 3A the same door has a red WRONG WAY sign facing the landing.
The return walk after the jay brought up Open at (61, -525). The floor
vote reported the bedroom there with Max still outside. Both versions
of the house now check the same threshold before announcing the room.
Another visit confirmed the landing and WRONG WAY at (61, -525),
then the bedroom and the poster at (-33, -396) on the way out.
Inside, Home reads the DEATH ON DEMAND poster and the writing above and
beside it. Another WRONG WAY sign sits above the blue shelves to the right.
The intact and broken snow globe descriptions both include that sign. Similarly, 111 and the fire extinguisher are in the boys'
dorm corridor. From inside 111 the same door is beside Nathan's diploma.

In 3A the jay can be on the shower, the banister or a shelf. The
interaction belongs to the corridor map at every perch. The scanner
follows the bird into the bathroom, with floor positions for the
light switch, the shower and the shelf. At the banister the player
triggers the next flight by walking close. The scanner uses the
corridor's `DNEVolume_1` for that destination only while the bird is
there. Home then describes the jay on the rail. In the closed-window
test, approaching the rail sent the bird to the shelf. Scare made it
hit the window and fall. Quick Undo brought it back to the shelf.
With the window open the same action sent it outside. During the
flight the automatic focus reader waited and the scanner dropped
the now-empty banister.

The bird's head moved a few centimetres around (-346, -1137, 431)
while it perched on the fence. In flight the scanner target followed
it more than 50 metres out of the yard. The game sets
`E4_6A_OldFarm_BirdFailPhoto`, a different fact from the one tested by
Photo. The scanner now describes the empty post as a landmark, using
the same stand point. Quick Undo at the post restored the real Bird
interaction and Max photographed it. On one approach the Photo
prompt opened only 0.35 seconds before the original squirrel cue.
Automatic focus gives just the button and Photo while the prompt
is open. On a repeat approach the game offered “1 Photo” 1.25 seconds
before the description of the squirrel. The bird's departure followed
2.71 seconds later. Facing the bird explicitly still includes its name.

Five patches of straw use the barn's floor triggers. Max stepping on
one starts a one-second wait before the game offers Search. The
scanner lists the visible patches on the ground floor first. Home
uses each patch's own surface description. After contact the native
action takes over. The triggers are DNEVolumes 11, 4, 5, 8 and 3
in OldFarm, matched via the five WalkedOn facts. Finding the hatch
ends the search. Rewind restores the earlier locations.

The visit through the gap in the wall covered leaving and coming
back. Each of the four unsuccessful searches played before the real
one. The fifth revealed the hatch. Standing directly over a patch
could leave it below the camera's tilt limit. Offsetting the approaches
got Max to all five Search prompts. The corner and aisle initially
needed a second approach, so their targets now allow extra room to
turn. Each stand point lies within its trigger.

At the bunker entrance, the keypad belongs to the barn and the steel door
belongs to the Dark Room. Both stand points are in the corridor, at
`(-71, -438, 17)` and `(34, -438, 17)`. The scanner includes these two
targets from the corridor when the game makes them available. Both filter
changes preserve the native floor and object identities for navigation.
In the loft, the interaction for the hook below shares a standing
point with the one on the floor. A separate approach beside the
loft railing at (-170, 450, 766) brought up both Look and Attach
without walking back down.

Jumping down and asking Chloe to help again gives a shorter boost.
On a return from the loft, the Pull prompt on the platform can now
refer to the motor with the rope attached. Its second fall throws
up dust. The upper hook stayed attached through that pull, a second
climb and Quick Undo. Home follows the hook on both views from below.
With both hooks set, the next pull broke the lock. After the shot,
Max was at ground height (7, 260, 377). After two undos, the full
scanner list still showed Old Motor in the loft. Its action requires
`MaxOn2ndFloor`. The planks and a hay bale (`InterpActor_13` and
`InterpActor_49`) blocked the ground route to the tractor. A second
case, after just one climb, put Max at (6, 260, 377). Both
`MaxOn2ndFloor` and `PadlockGood` were true. The hatch needs the first
flag off and the second on. There are similar [reports from other
players](https://steamcommunity.com/sharedfiles/filedetails/?id=3392164234).
In another run Max attached the upper hook first and asked Chloe to
attach the lower one. The new warning played at (7, 261, 377) after
the lock broke. The first Quick Undo restored the lock. The second
freed the bottom hook. The full scanner list included Hook again,
but Max was still behind the planks with no prompt in focus.

The game's placement retry can take Max's height from the cutscene's
staging point after restoring her horizontal position on the loft.
`scenes/barn_motor.lua` disables the final ground snap for Max in
`PushOldMotorGood_RTC` so the retry uses her animated height. The reader
still describes the obstruction within 45 cm of the observed position
with the loft flag set. Navigation follows her physical floor.

Two other runs returned Max to the loft at (7, 261, 851) and
(7, 260, 851). Both jumps played their descriptions as the game
took over. Max descended to the keypad, opened the door and stopped
at (151, -882, 83) in the supply room. The game also ran the outdoor
bird's flight at this spot. Replaying the captured positions and
scene clocks with the yard check kept the underground section quiet.
A new run in the yard still announced both squirrel shots.
The Food and Water shots match `TX_Food_CerealBox01_D` and
`TX_Food_WaterBottle01_D`. The middle setting played by the shelves,
then the studio description followed Max through the strip curtain
on the way to the two vials in the tray. The electronics
cupboard's description queues before its new Search prompt. Party runs
checked coat check, the pool, both sides of the men's room door and
the guest list route through the front curtain into VIP.
On the other route the high window photo uses a narrow strip
on the deck in Pool's `DNEVolume_0`. Walking to (2496, -3776, 8)
and turning to face the twin moons brought up Photo. Approaching
the reel from the east brought up Look and Push. After the rewind,
the walker reached the back curtain and Enter took Max inside.
From the lounge, a walk to (342, -2733, 4) at the front curtain
offered Leave. Walking back from the deck restored Enter.

In the dorm, the approach by the window at (73, 2903, 6) brought up
Footprints. Photo played the description as Max held up her camera.
Home and Look covered the board outside 106. The main
lettering reads "CAN I HAZ ART?" A small mark above the face could
not be resolved confidently. In room 111 the computer and projector
descriptions follow the change from monochrome images to Nathan's
inbox. The isolated run used the computer, examined the scuffs and
moved the couch before carrying the phone back to Chloe. Approaching
Nathan's door from the couch left Max too far back to leave. Using
`(-185, 1265, 2)` inside the room brought up Leave when she turned to
face the door. The approach from the hall still gave Enter. A return
trip after photographing the footprints and reading the slate at 111
played the break-in, the exit and the shorter second entry. The room
reader switched from the projection screen to the hallway and back.

The dorm test also exposed an interrupted conversation which stayed
registered after Max went inside. The [dialogue check](../src/dialogue/playback.lua)
allows the known background voices behind the dorm doors to yield only
when their audio component is inactive and no subtitle is showing.
It still waits for foreground lines, including Max's remark at the
slate outside 111.

In the studio, the short discovery shot shows the labeled spines before
Max takes three binders down. Their order was checked against the
[cupboard shot](https://www.youtube.com/watch?v=seZ_piNcAy0&t=13821s)
and the lettering on `TX_Papers_DarkRoomNames01_D`. Home on either
selectable binder on the desk gives the two rows in full. The closed
cupboard reveals no names.

In 9B, two scanner goals use the live hideout volume and grave path
trigger. The hut uses the rotated bounds of `DNEVolume_1`, model 6.
The direct walk crossed `FaceTrigger_1` and Max arrived first. On the
other route, the reader waited for Max's reaction to the rat before
describing the hideout. Home repeated the untagged version twice.
The [painted threat](https://www.youtube.com/watch?v=seZ_piNcAy0&t=17239s)
and [arrow](https://www.youtube.com/watch?v=seZ_piNcAy0&t=17228s)
match the lettering in the game. When `E2_3A_MIN_RachelWasHere` is false
the map hides both `TX_Decal_MaxWasHere_D` and `TX_Decal_JnkyShed04_D`.
They supply Max's name, the circles and the threat.
On one walk from the hut, Chloe crossed the route. Autowalk reported
an obstruction, then her arrival started the scene about 13 seconds
later. A cue on the last stretch of her walk describes her continuing
through the wrecks. It yields to the grave scene and other speech.

[Object tests](../tests/lua/episode4_world_ownership.lua) check per-room
counts, automatic ownership, state changes, dialogue, rewind, repeat and
scanner filtering at the party and the underground door.
[Reader tests](../tests/lua/world_looks.lua) exercise fixed actors and aliases.
[Room tests](../tests/lua/scene_descriptions.lua) exercise the scanner and
entry callback. These offline checks cover all registered actors and fact
edges. Native playback of every individual action, boundary and alternate
branch was not exercised.
