# Episode 4 movies

The [English tracks](../src/cutscenes/tracks/en/episode04/) cover all six Windows story videos in `Content/Movies/Episode04`. The other six files are Switch or Japanese variants. Each English track has its own entry in the [dialogue table](../src/cutscenes/tracks/dialogue.lua).

| Film in story order | Cues | What changes on screen |
| --- | ---: | --- |
| [Previously](../src/cutscenes/tracks/en/episode04/bik_previously_e4.mp4.ad.srt) | 8 | Max wakes in class. Nathan aims his gun. Max sounds the fire alarm and Chloe knocks him down. Brief gaps in the recap show the diner, Kate on the roof, Rachel's flyer, William taking a photo and Max back on campus. William steps aside at the door. The film cuts away before we see Chloe. |
| [Family photos](../src/cutscenes/tracks/en/episode04/bik_e4_2c_pola.mp4.ad.srt) | 14 | Seven photos burn away and seven replace them. The fair gives way to William's funeral. Chloe sits alone, Joyce marries David, and Chloe glares at him over a birthday cake where the gift-wrapped pickup used to be. Chloe dances with Rachel, stands over Nathan in the bathroom and helps Max carry a board upstairs. |
| [David away](../src/cutscenes/tracks/en/episode04/bik_e4_3d_transition_davidaway.mp4.ad.srt) | 2 | Chloe backs out with Max beside her. The driveway is empty behind them. |
| [David home](../src/cutscenes/tracks/en/episode04/bik_e4_3d_transition_davidhere.mp4.ad.srt) | 2 | The same departure reveals David's parked car and its plate, TRDTCTV. |
| [Junkyard](../src/cutscenes/tracks/en/episode04/bik_e4_7a_junkyard.mp4.ad.srt) | 16 | Max chases Chloe from the barn to the junkyard. They dig. Max recoils and covers her mouth. The track waits for Chloe to say Rachel's name before identifying the grave. Max holds Chloe near the crab sign. A translucent doe watches, then fades. |
| [Teaser](../src/cutscenes/tracks/en/episode04/bik_teaser_e4.mp4.ad.srt) | 6 | A binder and portrait bear Kate's name. Pill bottles and a drink sit on the glass table. A gloved figure fills a syringe. Lightning illuminates a tornado. |

## Evidence and checks

The review used the installed Windows videos and soundtracks, the English WebVTT files for the recap, junkyard and teaser, and the [remastered walkthrough](https://www.youtube.com/watch?v=seZ_piNcAy0). The [Dark Room transcript](https://life-is-strange.fandom.com/wiki/Episode_4:_Dark_Room_-_Script) provided story context. The recap's MP4 audio omits some dialogue heard in the walkthrough. Its timing protects all 39 English subtitle entries, including the exchange with Wells. The junkyard protects 16 entries and the teaser both whispered pleas. The photo montage and driveway films have no spoken dialogue.

The cooked living room maps for 2C and 3B reference the photo and driveway movies respectively. The Windows junkyard movie spans the barn departure and daytime discovery. The [scene catalogue](../src/cutscenes/episode4.lua) also covers those events on separate 6A and 7A Matinee clocks. The party departure named `GirlsLeaveToJunkyard_Bink` belongs to the 8C Matinee.

The [Lua test](../tests/lua/cutscenes.lua) runs all six tracks through the movie scheduler at 20 samples per second and checks dialogue boundaries. The [Python test](../tests/test_cutscene_tracks.py) checks file identity, duration, deployment requirements and story details. Offline speech checks rendered all 48 lines with Microsoft Zira at its default rate and at +3. Even from each cue’s last allowed start, the final voiced sample preceded the next cue, dialogue guard or end of the movie. Slower speech or rereading close to dialogue can still be cut short by the dialogue guard.

Isolated Windows runs on December 17 logged all 14 family photograph cues in 2C and all 16 junkyard cues in chapter 7B, through the fading doe. The latter uses the movie with `7a` in its filename. After opening the locker and calling Chloe, both driveway cues played on the route where David left. The recap, David's parked car and teaser were reviewed in the movie files. In-game scheduling for these three remains unverified.

Restarting at Alternative Beach went straight to the opening scene.
The checkpoint skips the recap node. In the Windows controller, both
`CutsceneIndex` dictionaries list the four middle films. The lookup
for a missing key goes directly to the video-ended event. Neither
`BIK_Previously_E4` nor `BIK_Teaser_E4` has a source in these dictionaries.
The last chapter returned to the title after the reveal. At the end
of a story playthrough, the statistics widget also has a separate
`OnPlayTeaser` call. In this build that function constructs a movie
name and returns without starting playback. The tracks remain available
if the story player supplies the corresponding movie and clock. The
purchase screen uses a different trailer player.
