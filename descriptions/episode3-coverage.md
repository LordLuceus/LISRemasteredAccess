# Episode 3 scene coverage

The English descriptions follow the playable story from the dorm to the changed Price house. The [scene catalogue](../src/cutscenes/episode3.lua), [reply registrations](../src/cutscenes/episode3_choices.lua), [room settings](../src/descriptions/episode3_rooms.lua) and [movie tracks](../src/cutscenes/tracks/en/episode03/) feed separate readers.

The Windows package census found 180 Episode 3 maps, including streamed and persistent maps. Of 590 Matinee actors with interpolation data or director tracks, 366 have an enabled camera cut and 351 of those have positive duration. Twenty-three maps contain interaction actors. These counts include loops, alternatives and staging. The shipped English submenu has 16 chapter labels, including Nightmare and Alternative Chloe's House. Their presence alone does not establish a playable chapter. The story order and branch reference is the [Chaos Theory transcript](https://life-is-strange.fandom.com/wiki/Episode_3:_Chaos_Theory_-_Script).


| Story order | What the player can hear |
| --- | --- |
| Recap and girls' dorm | The recap and campus films lead into Max asleep at her desk, the episode title, her rabbit and Chloe's two text messages. Dana and Taylor have reply framing. On the Kate-dead route, Max can examine the portrait, candles, barricade tape and messages outside Kate's room. |
| Dorm courtyard and main campus | The clock tower and lit paths, Wells sitting down on the steps or catching Max, the squirrel among the fireflies, Chloe startling Max and showing the keys, and Victoria approaching Jefferson while the girls listen from cover. |
| School at night | The locked door, phone call, blast, opening the restored door from inside, files on the principal's desk and the money in the drawer. The money decision and both outcomes have descriptions. The picture reader covers the students' records, Nathan's drawings and Warren's different chemistry grades. |
| Pool, locker rooms and getaway | Both locker choices, opening a door from the other side after rewind, the pool lights, both girls entering the water, the three held conversation shots, the guard's flashlight, hiding and rejoining Chloe, the getaway in the truck and the return to Chloe's house. |
| Morning at Chloe's | Waking up, taking the selfie, the closet, accepting or declining the dare, Rachel's clothes and the mirror photograph. Downstairs, Joyce cooks, the girls eat and look at the album, Chloe distracts Joyce and David comes home. His laptop profiles, the family decision, both outcomes and the follow-up conversations have separate readings. |
| Two Whales, RV and truck | Arrival, the outdoor conversations, Alyssa's warning and accident, spilled beans and drink, both routes to the keys, both dog outcomes, the conditional gun choice and the RV search. The six album pages reveal Rachel's relationship with Frank. Chloe's reaction and the truck argument continue on their own clocks. |
| Dorm photo and childhood home | Chloe drops Max at school. The snapshot takes her back to the Price kitchen. William and young Chloe inspect the print, work at the stove and pose for another photograph. The phone, the keys under the hat, alternate hiding places, the key finder and the bus departure have their own cues. Four family photographs change in the movie. |
| Changed campus, bus and Chloe's door | Max sits with the Vortex Club in unfamiliar clothes and passes Warren holding Stella's hand. The ending follows the bus, David driving, the stranded whales, William answering the door and Chloe's wheelchair. The teaser shows the party poster. |

The scanner has settings for 22 locations. The picture viewer uses exact texture identities for 136 English close-ups, with automatic speech delayed for associated game voice lines. The journal already contains the ten Episode 3 photo slots. [Close-up catalogue](episode3.en.json) and [world Look registrations](../src/descriptions/episode3_world_objects.lua)

## World objects

The 155 targets in the original non-camera inventory have 190 enabled Look branches across 21 playable maps. This uses the same native action filter as the [Episode 2 inventory](episode2-inventory.md). A target can offer a close-up or a timed camera on another branch. Existing registrations for those branches and for actions such as hiding William's keys are additional to these totals. The unused Nightmare art classroom and hallway contain another ten targets, all outside playable progression.

| Streamed map | World targets | Look branches |
| --- | ---: | ---: |
| `E3_1A_Bathroom_LD` | 2 | 3 |
| `E3_1A_Corridor_LD` | 6 | 7 |
| `E3_1A_DanaRoom_LD` | 4 | 5 |
| `E3_1A_MaxRoom_LD` | 6 | 11 |
| `E3_1A_VicRoom_LD` | 6 | 6 |
| `E3_1B_CampusB_LD` | 6 | 8 |
| `E3_2A_ArtClass_LD` | 3 | 4 |
| `E3_2A_Corridor_LD` | 12 | 14 |
| `E3_2A_PrinOffice_LD` | 12 | 12 |
| `E3_2A_SciClass_LD` | 4 | 4 |
| `E3_3A_SwimPool_LD` | 33 | 37 |
| `E3_5A_Bathroom_LD` | 3 | 3 |
| `E3_5A_ChloeRoom_LD` | 8 | 18 |
| `E3_5A_Corridor_LD` | 1 | 1 |
| `E3_5B_Garage_LD` | 2 | 4 |
| `E3_5B_Garden_LD` | 1 | 1 |
| `E3_5B_LivingRoom_LD` | 9 | 10 |
| `E3_6B_DinerPark_LD` | 12 | 13 |
| `E3_6B_Diner_LD` | 10 | 12 |
| `E3_6B_InsideRV_LD` | 11 | 13 |
| `E3_8A_LivingRoom_LD` | 4 | 4 |

The catalogue matches the streamed map, actor instance and triggered fact. Object bindings, prop artwork and the native story conditions distinguish similar targets, including the four fallen birds, the two diner inscriptions and the dorm slates after each rooftop outcome. An isolated pool run selected the ten available graffiti targets, both mirrors and the vending machine. A diner run selected Frank's beer, the inscription on the surviving-Kate route, the school poster and the TV. A dorm run showed Taylor at the sinks, the lipstick smear, Max’s and Taylor’s slates, Dana’s sticker and Lisa in her pot. All three runs returned to the native menu and verified the real profile hashes. Other branches were checked against shipped data and the available art and footage. Live coverage is sampled.

### Additional camera and Open branches

The table excludes generic camera actions. A separate comparison with the shipped actions found 47 non-picture Look triggers missing from the reader outside the unused Nightmare maps. The catalogue now includes 38 of those triggers, including the first Looks at objects previously covered only on a later Look. The dorm boards use the corresponding artwork for each rooftop outcome.

Open also triggers descriptions for the blue desk drawer in Chloe's bedroom, Victoria's wooden drawer and four overhead cupboards in the RV. The living-area cupboard keeps its Home caption, but only ordinary Open triggers it automatically. The choice branch has its own narration. Chloe's dresser drawer has a scanner caption only because opening it displays a picture. The desk caption describes the visible exterior. The reviewed footage shows the Open prompt but does not establish the drawer contents. These registrations use actor identities and the shared dialogue and rewind checks. Automatic playback still needs an in-game check.

Nine Look triggers remain outside the catalogue pending visual review: the office whisky bottle, pool dummy, David's gun, upstairs poster, diner graffiti, RV baggies, childhood DVD and both snow globe Looks. This comparison excludes picture actions and does not count every other interaction as a Look.

## Evidence and limits

Remastered gameplay, frames from the installed Windows movies, and the shipped dialogue graphs and scene clocks supplied the timing and staging. Isolated chapter entries covered the dorm, campus, school, pool, Price house, diner, RV, truck, childhood kitchen and changed campus. Separate staged previews checked the road outcome, gun choice, family confrontation, declined kiss, money theft, key finder and last optional photograph. A staged preview can omit a prop or character supplied by prior gameplay. Normal footage supplied those details. [Remastered chapter walkthrough](https://www.youtube.com/watch?v=NXfEwKVFdcM) and [alternate decisions footage](https://www.youtube.com/watch?v=kF-TtWP-YJ4)

Normal progression goes from the nighttime getaway to waking at Chloe's. The packaged Nightmare maps belong to a planned sequence. The short school drop-off moves directly into Max's dorm-room photograph. No Jefferson reply prompt appeared during that transition. The ending plays as a Windows movie. Duplicate staging actors, background traffic, abandoned dialogue and the alternate-platform movie files have no additional English Windows cues. [Episode 3 production notes](https://life-is-strange.fandom.com/wiki/Episode_3:_Chaos_Theory)

The diner recognises pages from the topics actually shown after rewind. Pages consisting only of shared labels or navigation cannot identify a speaker and keep the normal answer reading. The science-machine dialogue graph has no verified playable prompt on the classroom ingredient route.

The isolated runs verified real-profile hashes. An early title enumeration exited in the menu, and one school capture reported a shutdown fault after the menu return. Subsequent runs selected a single chapter and allowed more time in the native menu before closing. Native logs confirmed queued speech at the diner arrival and the changed campus. An initial ending run exposed seven missing installation files. After updating deployment, all 13 ending lines were spoken within their authored cue windows, including the wheelchair reveal. At the opening, pressing Home repeated the moon caption. Branch previews, timing checks and logs do not establish end-to-end playback for every optional route or speech rate.
