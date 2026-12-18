# Episode 4 pictures, investigation board and code entry

The [English close-ups](episode4.en.json) cover all 200 textures exported from
`ShowPicture/Episode04`. The [picture reader](../src/descriptions/picture.lua)
identifies each page by its displayed texture. Home or D-pad up repeats it.
The game's Read command supplies the full text of documents where available.

## What appears in the viewer

The ten layers in `E4_ShowPicture` contain 146 objects and 209 ordered page
references, including 29 conditional pages. The last three columns count
distinct texture paths, those with English Read text, and those with a
delay for Max's voice or the unlock announcement. The board in 3C changes
as Max returns with evidence.

| Layer | Pictures and branches | Objects | Pages | Textures | Read | Delayed |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 2A | Letters to Chloe, family photographs, parenting books and the doctor's letter | 9 | 9 | 8 | 5 | 8 |
| 2B | Chloe's computer, cards and snapshots, the Prices' bills, foreclosure notice, whale and missing-person stories | 14 | 27 | 22 | 16 | 19 |
| 2D | Back in Chloe's room. Her computer and mementos reappear under new names. Both money choices share the same page image. | 6 | 15 | 14 | 9 | 12 |
| 3A | Hair dye, butterfly print, William's picture, email and magazine pages | 6 | 6 | 6 | 3 | 6 |
| 3B | David's photographs, camera plan, laptop and family papers. Petition, answering machine, family argument and Kate outcomes change the available pages. | 12 | 25 | 25 | 16 | 19 |
| 3C | David's surveillance and coordinates, Frank's records, Nathan's school file, phone, SIM and texts. The two suspension branches have different threats at the same time. | 65 | 77 | 75 | 62 | 58 |
| 3E | If Kate survived, her family portrait, cards, flowers, letters and drawings at the hospital | 4 | 6 | 6 | 3 | 5 |
| 4A | Beach protest flyer | 1 | 1 | 1 | 1 | 1 |
| 5A | Boys' dorm notices and map, Nathan's mail, photographs, belongings and Chloe's note. Reporting Nathan and harming the dog affect the viewer. | 17 | 25 | 25 | 20 | 24 |
| 6A | Farm correspondence and portraits, construction estimate, instructions, computer and binders, newspapers with both rooftop outcomes | 12 | 18 | 18 | 10 | 15 |
| **Total** | | **146** | **209** | **200** | **145** | **167** |

On the dorm map, Read supplies the graffiti and the two joke names.
The description adds the room numbers, the original first names beneath
the crossed-out ink and the position of the obscured name opposite 108.

The review compared all 177 distinct images with their captions and checked
the 23 duplicate paths by PNG hash. Identical photographs can have different
voice lines in the garage and on the board. The 170 distinct automatic and
per-page cues use the shipped English `DurationINT` values. Their start offsets
are zero. New delays round the longest applicable line plus half a second up
to a tenth. Existing longer board delays remain where a cue is bound.
The locked PIN and PUK pages have no unlocked-message delay. The first
unlocked message is `NathanPickLock_SP03`. It opened 1.45 seconds after
the red screen announcement in play. Its automatic read waits 5.9 seconds,
allowing for that announcement and the 5.379-second phone introduction
where played. Home remains immediate.

The visual check used `Episode04__Menus.ini` alongside the art. Nathan's
October 7 reply shows 10:52 PM on both the phone and printout despite an AM
in the Read text. The Read text clarifies a partly covered 6:19 PM on the
pines photograph. Rachel's newspaper caption omits a conflicting age.
The clues preserve plate letters, distinguishing damage, digits, dates and
highlighted entries on their own pages. They leave the deductions to the player.
The surveillance stack includes the tape just visible on the edge of a
truck photo. The six full ledger pages give the dog names in page order.
The player can use Read for the transactions. On October 7, the first
entry on paper says 12:10 AM, while Read says PM. The caption follows
the handwriting. The final board shows individual transactions.

If the game supplies the Read text just after the picture, the
notice that text is available queues with that picture's description.
The [reader tests](../tests/lua/picture_descriptions.lua) also check
that it yields to a new speaker. This ordering was simulated.

## Investigation and code entry

The [board reader](../src/scenes/investigation_board.lua) describes each
layout on entry and repeat. Home and D-pad up add a description of the
item at the cursor from the [object catalogue](../src/descriptions/episode4_world_objects.lua).
This still works when Look is missing. In the Windows level, the Look
conditions for David's third coordinate sheet check the first sheet's
selection and inspection flags. Filling all slots with the third sheet
but without the first can leave only Deselect on that clue. The reader
keeps the game's actual actions. It reports selection progress when the facts
are known. Help explains the white hatching and outlines. The native
[tutorial reader](../src/hud/tutorial.lua) handles the introduction under
`Tuto43`. The [walkthrough](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11010s)
shows the seven stages and their counters.

| Group | First view | Next view |
| --- | --- | --- |
| [Nathan](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11070s) | Seven clues, four slots | [Four items](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11208s), then the phone keypad and unlocked messages |
| [Frank](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11396s) | Seven clues, two slots | [Six ledger pages and a list](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11568s), three slots |
| [David](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11730s) | Nine clues, three slots | [Four coordinate sheets and seven photos](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11970s), three slots |
| [Final board](https://www.youtube.com/watch?v=seZ_piNcAy0&t=12124s) | Nineteen clues, three slots. The party flyer on the right has Look only. | [The selected items](https://www.youtube.com/watch?v=seZ_piNcAy0&t=12330s) retain white outlines. |

The 64 clue actors with selection metadata and the separate flyer account for
65 board targets. The flyer's actor, `LiSInteractionActor_Nathan_8`, opens
the same page as Nathan's fourth clue. Its shorter voice line fits under
that page's longer delay. The review matched Look names to picture
numbers for each of the 65 placements. On the final board, the [upper
left texts](https://www.youtube.com/watch?v=seZ_piNcAy0&t=12132s) belong
to Nathan's second clue, actor 9. The [rightmost
printout](https://www.youtube.com/watch?v=seZ_piNcAy0&t=12148s) belongs
to his fifth clue, actor 10.

Isolated 3C runs covered all seven boards, the plate picture, the phone
and the final discovery. The game can show Quit or change the initial
focus a moment after the layout. Those automatic lines now queue so
the introduction can finish. During one visit to David's board, Home
came before the game had registered any prints. The first read included
the red pickup in License Plates Pictures and the description of the
board. Focus moved from clue 2 to clue 6 in about a second. Home
then described Max outside a brick building. Tests checked the same
change when Home arrives just after the prints register, and controller
help during a move. A new command or closing the board cancels any
pending request. On the final board the available targets
fell from 20 to 15 to 11 as selections were made. The flyer still offered
only Look and took no slot. The third selection started the laptop scene.

The [code reader](../src/hud/padlock.lua) uses the [live widget](../src/hud/padlock_view.lua)
and [English prompts](../src/lang/en/interface/interactions.lua). All twelve
backgrounds in `TX_Picklock_E4` were reviewed separately from the table.
David's lock has two identical closed images with different paths and an
open shackle. Nathan's phone has PIN, PUK, both error messages, a locked
screen and a red home screen. The bunker keypad has worn keys and amber,
red or green lights. The view graph sets the lock image from
`GetCurrentTexture`. The reader uses that getter only in the live widget's
callbacks. It announces an observed result once, keeps ordinary digit changes
brief and repeats context with editable digits on request. Home
includes the latest digit and any error, clearing their short automatic
announcements. A terminal result returned as the widget disappears is
kept even when that check comes from Home or Help. Unknown art
retains the ordinary code readout. A submission alone cannot establish
success or failure.

The cooked `BP_LiSPickLockWidget_View` graph sends Confirm through `Apply`.
The on-screen button enters the same logic directly. Both refresh the
image just after `OnApply` and refresh it again after `OnFinalFailure` on
the delayed failure path. The reader checks the texture after these
widget events and graph continuations. It reuses the last displayed digits
because the game can hide or replace the wheels during submission. A reset
to the original background silently restores the repeat description.
The periodic presence check reads neither digits nor textures.

Isolated 3B runs on December 17 confirmed the garage description, the
four initial zeroes and Home repeat. On submitting 0000 twice, both
`Apply` and `Confirm Pressed` returned the closed lock each time.
The captured lock looked unchanged. Max reacted audibly. The reader
did not invent a separate visual error. With the right code, the reader
announced the open shackle before the lock disappeared. The first page
of David's file followed. Offline tests cover Confirm,
the on-screen button, the delayed reset, repeated errors and callbacks
from an older keypad.

On Nathan's phone, three incorrect PINs each produced one error readout.
The game switched to the eight-digit PUK prompt. No separate Phone Locked
screen was observed. An incorrect PUK produced the PUK error. Entering
the digits on the SIM card led to the red home screen and an eight-page
viewer. The direct PIN route also produced the red screen. The first
unlocked picture began speaking 7.4 seconds after that announcement.
At the bunker, both the red error light and green success light
were detected and announced. The reader reported each selected digit
without repeating the whole keypad. Offline tests also cover the
controller Repeat gesture on an Episode 4 keypad. If the game moves
the cursor on that same Right press, the final digit position queues
after Repeat when the player releases Right. Physical gamepad
routing was not checked.

## Episode and chapter pictures

The [menu reader](../src/menus/main_menu.lua) describes the cover after
the selected action, then each chapter photo after its title and any
visible collectible count. A change of action keeps the cover quiet.
Home includes the image. The [English lookup](../src/descriptions/episode4_chapters.lua)
uses each displayed title. The third and fifth chapters both load
`E4_2B`, but one photo shows the hospital bed and the other the stairs.
The separate Hospital chapter can disappear depending on Kate's story.

The images were reviewed from the Windows textures. The nineteen title,
texture and level assignments agree between `EpisodeDef4` and the level
widget's `Levels_Array_Episode4`. The episode uses `E4_Splash`. The
Parking Lot card uses `E4_8C_Parking1`, with red doors and a party banner.
The night junkyard card shows one moon. The [menu tests](../tests/lua/run.lua)
exercise all titles, changes to the count and returning to the options.
In Collectible Mode, the copied profile offered seventeen chapters,
from Alternative Beach through Parking Lot. Each title matched its photo.
Six displayed a collectible count before the description. Home repeated
the Parking Lot photo. Back returned to Continue and the cover.
A [menu test](../tests/lua/main_descriptions.lua) changes chapters and
presses Home before the next menu poll, then checks that the new photo
plays once and remains available to Repeat. The pool
and evening junkyard cards were verified against the assets and tests.

## Choices book

The [statistics reader](../src/menus/choice_stats.lua) reads the illustrated
decision after the outcomes, percentages and player's selection.
The [photo lookup](../src/descriptions/episode4_choice_photos.lua) matches
the English page title, major or minor page and complete set of outcome
labels. It ignores order, leading dashes and straight versus curly apostrophes.
The [captions](../src/lang/en/interface/menus.lua) describe the print
beside each decision. For example, Alyssa sits by the pool in the picture
for both results. The check mark tells you whether Max helped her.

The review compared the Windows textures with the
[major](https://www.youtube.com/watch?v=seZ_piNcAy0&t=17825s) and
[minor pages](https://www.youtube.com/watch?v=seZ_piNcAy0&t=17850s).
`EpisodeDef4` assigns a single image to each of four major and eight
minor decisions, covering 26 outcomes. Two minor slots are transparent
with no results. The extra picture of Nathan's door and unused strings
about the break-in and evidence in the Dark Room have no displayed rows.
The small phone picture shows the last four texts in
[Kate's conversation](https://www.youtube.com/watch?v=seZ_piNcAy0&t=7820s),
checked against the English messages. [Tests](../tests/lua/episode4_choice_photos.lua)
exercise both stats modes and repeat after updates.

Extras showed the first three major and seven minor decisions on the
partially completed copy. The captions matched all ten in both World
and Friends. Home repeated the outcome and picture. The two remaining
decisions concern Victoria and Alyssa at the pool. The completed book
in the linked footage includes them both.

On first opening the book the game held old numbers behind a spinner.
In two new visits the reader waited about 4.6 seconds for the visible
results. Home and Down during loading reported the wait. The book
opened on the first decision. A short Down press moved to Warren's
fight, where Home repeated the outcomes and photo. Switching between
World and Friends and between major and minor pages read each new
page once.

## Journal and review boundaries

The [journal](journal_photos.en.json) has ten Episode 4 slots. Both the hint
sketch and the earned photo for each matched the re-exported PNG hashes.
An independent read of the five installed `CollectibleDefinition` assets
matched each thumbnail to a single typed texture export. The resulting
50 pairs matched the authored native slot order and all 100 journal hashes.
Review covered Chloe, the nest, the whale, footprints, the cairn, squirrels,
the bird by the windmill, the owl, Justin and the two moons. Four captions
changed after visual review. The [photo guide](https://progameguides.com/life-is-strange/all-photograph-locations-in-life-is-strange-remastered-episode-4/)
and [Dark Room transcript](https://life-is-strange.fandom.com/wiki/Episode_4:_Dark_Room_-_Script)
provided sequence and branch context.

Of 303 picture action rows, 286 are enabled and 283 match a definition by
explicit identifier or triggered fact. The two unmatched preliminary Nathan
actors have no target or clue metadata. The third, `NathanPickLock_0`, leads
to the [unlocked texts](https://www.youtube.com/watch?v=seZ_piNcAy0&t=11304s)
already present on the phone. Of the five definitions without a matching
enabled identifier, the extra computer, mail and David groups repeat existing
pages. Nathan's exhibition poster has both reviewed art and a world Look.
The last definition names `TX_E4_2A_ChloeRoom_Photo_SP01`, absent from the
package indexes, with no matching action or English text. The childhood
photo in the [focus sequence](https://www.youtube.com/watch?v=seZ_piNcAy0&t=3620s)
uses separate art. The [focus reader](../src/scenes/polarewind.lua)
describes the overlapping images alongside the tutorial. Home or D-pad
up repeats the picture during the puzzle. Both Refuse and direct Accept
reached the puzzle in play. On the direct Accept run, the Focus prompt
appeared with the album at the bottom of the screen. Choosing I Don't
Know before Accept left the camera facing Chloe, with no prompt.
On a repeat run the new hint described the open album. The photo sits
between two notes on the [left page](https://www.youtube.com/watch?v=seZ_piNcAy0&t=3470s). Looking down
and left from Chloe's face revealed Focus On The Photo. Space started
the puzzle and the picture reader spoke with the tutorial. The hint
waits for Max to finish and stays silent when Focus is already offered.

The exported `Nathan_Clue08Step1` incident report has a caption but
no page reference or associated voice line.

The [compiler](../scripts/compile_descriptions.py) checked all 200 records
against the export inventory. A second export reproduced all 177 distinct
image hashes. Offline tests cover [picture lookup](../tests/lua/descriptions.lua),
[board navigation](../tests/lua/investigation_board.lua),
[widget callbacks](../tests/lua/padlock_hooks.lua) and
[scoped reads](../tests/lua/padlock_uncached.lua). This review used cooked
assets, English text and footage. Native playback of every individual
page and code-screen variant remains unverified.
