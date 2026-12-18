-- Authored dialogue protection for BUNDLED movie tracks, in playback seconds.
-- Keys match language/episode/movie identity, without the .ad.srt suffix.
-- Preserve these bounds when moving SRT cues; user overrides own their timing.
-- See descriptions/movies.md before adding a movie or another language.
return {
    ['en/episode01/bik_e1_7a_snowing.mp4']={{0,74.55},{80.5,97.2}},
    ['en/episode01/bik_e1_6a_dialend.mp4']={{17.75,23.3},{28.9,36.45}},
    -- The visions use storm sounds. The eclipse montages play to music.
    ['en/episode02/bik_e2_3a_vision.mp4']={},
    ['en/episode02/bik_e2_3b_vision.mp4']={},
    ['en/episode02/bik_e2_7a_eclipse1.mp4']={},
    ['en/episode02/bik_e2_7a_eclipse2a.mp4']={},
    ['en/episode02/bik_e2_7a_eclipse2b.mp4']={},
    ['en/episode02/bik_e2_7a_eclipse3.mp4']={},
    ['en/episode02/bik_e2_7a_eclipsekatealive.mp4']={},
    ['en/episode02/bik_e2_7a_eclipsekatedead.mp4']={},
    -- The English recap cuts between lines from Episode 1. Leave only the
    -- measured gaps open, including on a reread.
    ['en/episode02/bik_previously_e2.mp4']={{0,4.76},{6.4,9.64},{11.24,66.23}},
    ['en/episode02/bik_teaser_e2.mp4']={},
    ['en/episode03/bik_e3_1a_insertion1.mp4']={},
    ['en/episode03/bik_e3_1a_insertion2_alive.mp4']={},
    ['en/episode03/bik_e3_1a_insertion2_dead.mp4']={},
    ['en/episode03/bik_e3_8a_pola.mp4']={},
    ['en/episode03/bik_e3_7c_ending.mp4']={{131.1,155.65}},
    ['en/episode03/bik_previously_e3.mp4']={{0,3.4},{8.12,16.65},{19.42,58.85},{64.75,92.25}},
    ['en/episode03/bik_teaser_e3.mp4']={},
    ['en/episode04/bik_e4_2c_pola.mp4']={},
    ['en/episode04/bik_e4_3d_transition_davidaway.mp4']={},
    ['en/episode04/bik_e4_3d_transition_davidhere.mp4']={},
    ['en/episode04/bik_e4_7a_junkyard.mp4']={
        {27.65,33.25},{42.75,44.95},{48.1,49.9},{52.8,55.65},{57.9,59.4},
        {64.35,71.65},{77.85,79.25},{82.15,99.1},
    },
    -- Some of the recap's lines are absent from the MP4 mix.
    ['en/episode04/bik_previously_e4.mp4']={
        {0,4.4},{6.9,12.75},{21.75,23.8},{25.75,66.95},
        {68.65,88.15},{90,101.2},{103.75,117.95},
    },
    ['en/episode04/bik_teaser_e4.mp4']={{10.7,12.3},{16.7,18.55}},
}
