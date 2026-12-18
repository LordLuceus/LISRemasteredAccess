-- English windows measured in seconds on each owning Matinee.
-- The ten routes share the same animation and clock. After the last
-- possible pause at 30.64, Chloe walks on until she calls at 42.36.
local chloe_walk = {length = 43.727, ambient = 1, windows = {
    {33, 38.85, "scene_e4_night_search"},
}}

return {
    timelines = {
        E4_1A_Beach_LD_Extraction = {length = 58.893, windows = {
            {22.7, 31, "scene_e4_leave_beach"},
            {39, 47, "scene_e4_tide"},
            {49, 56.9, "scene_e4_cliff_light"},
        }},
        E4_1A_Beach_LD_Insertion = {length = 194.496, windows = {
            {7, 15, "scene_e4_surf"},
            {25, 29, "scene_e4_pilings"},
            {29, 34, "scene_e4_square"},
            {38, 45, "scene_e4_bicycle"},
            {50, 56, "scene_e4_dontnod"},
            {62, 69, "scene_e4_whales"},
            {73, 81, "scene_e4_title"},
            {87, 94, "scene_e4_shore"},
            {103.7, 110.2, "scene_e4_walk"},
            {190.95, 194.29, "scene_e4_sunset"},
        }},
        E4_2A_ChloeRoom_LD_ChloeDoor_Interact01 = {length = 14.862, windows = {
            {1, 8, "scene_e4_old_room"},
            {8.4, 14.4, "scene_e4_boxed"},
        }},
        E4_2A_ChloeRoom_LD_ChloeDoor_Interact02 = {length = 4.064, windows = {
            {0.5, 3.83, "scene_e4_old_room_exit"},
        }},
        E4_2A_ChloeRoom_LD_ChloeDoor_Interact03 = {length = 4.786, windows = {
            {0.55, 4.52, "scene_e4_old_room_return"},
        }},
        E4_2A_ChloeRoom_LD_ZenChloeRoom_ZenEnd = {length = 2.908, windows = {
            {0.33, 2.81, "scene_e4_from_spool"},
        }},
        E4_2A_ChloeRoom_LD_ZenChloeRoom_ZenLoop = {length = 34.833, loop = true, after_first_loop = true, windows = {
            {1, 7.3, "scene_e4_empty"},
            {7.5, 12, "scene_e4_hangers"},
            {20, 27, "scene_e4_bow"},
        }},
        E4_2A_ChloeRoom_LD_ZenChloeRoom_ZenStart = {length = 4.863, windows = {
            {0.5, 4.6, "scene_e4_sit"},
        }},
        E4_2A_ParentsRoom_LD_ParentsRoomEnter_Interact01 = {length = 4.066, windows = {
            {0.36, 3.85, "scene_e4_parents_in"},
        }},
        E4_2A_ParentsRoom_LD_ParentsRoomEnter_Interact02 = {length = 4.622, windows = {
            {0.55, 4.39, "scene_e4_parents_out"},
        }},
        E4_2B_Garage_LD_Give_FirstMedicine = {length = 64.656, windows = {
            {18.7, 23.8, "scene_e4_medicine"},
        }},
        E4_2B_Garage_LD_MajorChoice_Dont_Give_Medicine = {length = 76.186, windows = {
            {68.6, 75.7, "scene_e4_refuse"},
        }},
        E4_2B_Garage_LD_MajorChoice_Dont_Know = {length = 65.474, windows = {
            {61.5, 65.1, "scene_e4_again"},
        }},
        E4_2B_Garage_LD_MajorChoice_Give_Medicine = {length = 77.342, windows = {
            {13, 20, "scene_e4_reach"},
            {21, 30, "scene_e4_dose"},
            {52, 58, "scene_e4_last_breath"},
            {60, 67, "scene_e4_still"},
            {70, 76.8, "scene_e4_grief"},
        }},
        E4_2B_Garage_LD_MajorChoice_Main = {length = 98.162, windows = {
            {25.2, 28.3, "scene_e4_portrait"},
            {88, 95.6, "scene_e4_request"},
        }},
        E4_2B_Garage_LD_PhotoAlbum = {length = 29.399, windows = {
            {0.6, 7.4, "scene_e4_album"},
        }},
        E4_2B_Garage_LD_PhotoAlbum_LeftIntro = {length = 3.779, windows = {
            {0.29, 3.62, "scene_e4_album_glance"},
        }},
        E4_2B_Garage_LD_PhotoAlbum_TurnPage = {length = 18.268, windows = {
            {0.4, 2.9, "scene_e4_turn"},
            {13.8, 18, "scene_e4_photos"},
        }},
        E4_2B_Garage_LD_SickRoomDoor_Interact01 = {length = 4.165, windows = {
            {0.63, 3.98, "scene_e4_sickroom_out"},
        }},
        E4_2B_Garage_LD_SickRoomDoor_Interact02 = {length = 4.712, windows = {
            {0.58, 4.5, "scene_e4_sickroom_in"},
        }},
        E4_2B_Garage_LD_WakeUp = {length = 128.587, windows = {
            {2, 9, "scene_e4_morning"},
            {17, 24, "scene_e4_sleepover"},
            {32, 38.4, "scene_e4_cough"},
            {72.46, 75.72, "scene_e4_sits_back"},
        }},
        E4_2C_LivingRoom_LD_Insertion = {length = 119.679, windows = {
            {9.1, 14.5, "scene_e4_past"},
            {34.85, 38.69, "scene_e4_keys"},
            {39.14, 43.53, "scene_e4_burn"},
            {57.4, 67.1, "scene_e4_door_closes"},
            {87.65, 90.88, "scene_e4_comfort"},
            {116.6, 119.4, "scene_e4_promise"},
        }},
        E4_2D_Garage_LD_Insertion = {length = 82.12, windows = {
            {4.5, 12, "scene_e4_price_night"},
            {12.4, 16.3, "scene_e4_bedside"},
            {60.23, 62.43, "scene_e4_covers_eyes"},
            {69.87, 73.73, "scene_e4_meet_eyes"},
            {79.1, 81.92, "scene_e4_get_water"},
        }},
        E4_2D_Garage_LD_Tissues_Interact01 = {length = 28.196, windows = {
            {0.7, 6.3, "scene_e4_cloth"},
        }},
        E4_2D_Garage_LD_watch_movie = {length = 41.291, windows = {
            {1.6, 7.8, "scene_e4_disc"},
            {9.42, 13.21, "scene_e4_movie_light"},
            {13.39, 18.75, "scene_e4_movie_seat"},
            {19.84, 27.5, "scene_e4_movie_lean"},
            {33.05, 38.94, "scene_e4_movie_glance"},
        }},
        E4_2D_Garage_LD_water_chloe = {length = 28.358, windows = {
            {4.4, 6.6, "scene_e4_straw"},
        }},
        E4_2D_Garage_LD_water_chloe_DialOut = {length = 39.523, windows = {
            {37.64, 39.43, "scene_e4_movie_smile"},
        }},
        E4_3A_ChloeRoom_LD_BedSit_ZenEnd = {length = 2.633, windows = {
            {0.3, 2.6, "scene_e4_up_bed"},
        }},
        E4_3A_ChloeRoom_LD_BedSit_ZenLoop = {length = 41.47, loop = true, after_first_loop = true, windows = {
            {7.1, 14.5, "scene_e4_bed_room"},
            {22.4, 28.95, "scene_e4_bed_papers"},
            {29.35, 36.45, "scene_e4_bed_thoughts"},
        }},
        E4_3A_ChloeRoom_LD_BedSit_ZenStart = {length = 3.46, windows = {
            {0.45, 3.2, "scene_e4_bed"},
        }},
        E4_3A_ChloeRoom_LD_CHChloe_Photo = {length = 8.956, windows = {
            {1, 7.9, "scene_e4_chloe_photo"},
        }},
        E4_3A_ChloeRoom_LD_ChloeRoomDoor_Interact01 = {length = 4.104, windows = {
            {0.6, 3.89, "scene_e4_upstairs_out"},
        }},
        E4_3A_ChloeRoom_LD_ChloeRoomDoor_Interact02 = {length = 4.054, windows = {
            {0.55, 3.89, "scene_e4_upstairs_in"},
        }},
        E4_3A_ChloeRoom_LD_ChloeRoomDoor_Interact03 = {length = 5.112, windows = {
            {1.13, 2.95, "scene_e4_jay_passes"},
        }},
        E4_3A_ChloeRoom_LD_GoSearchDavid = {length = 82.594, windows = {
            {1, 6.6, "scene_e4_evidence"},
            {7.2, 12.9, "scene_e4_evidence_detail"},
        }},
        E4_3A_ChloeRoom_LD_Insertion = {length = 51.888, windows = {
            {0.8, 10.6, "scene_e4_wall"},
            {11.15, 17.92, "scene_e4_kate_pinned"},
            {19.45, 25.19, "scene_e4_return"},
            {25.28, 28.96, "scene_e4_blue"},
            {32.4, 34.94, "scene_e4_embrace"},
        }},
        E4_3A_ChloeRoom_LD_ZenInsertion_ZenEnd = {length = 2.633, windows = {
            {0.3, 2.6, "scene_e4_from_bed"},
        }},
        E4_3A_ChloeRoom_LD_ZenInsertion_ZenLoop = {length = 42.059, loop = true, after_first_loop = true, windows = {
            {7.1, 14.5, "scene_e4_bed_room"},
            {22.4, 28.95, "scene_e4_bed_papers"},
            {29.35, 36.45, "scene_e4_bed_thoughts"},
        }},
        E4_3A_ChloeRoom_LD_ZenInsertion_ZenStart = {length = 11.992, windows = {
            {0.12, 2.38, "scene_e4_bed_first"},
        }},
        E4_3A_Corridor_LD_ScareSpot1_LightsOn = {length = 4.002, windows = {
            {0.55, 3.85, "scene_e4_bird_out"},
        }},
        E4_3A_Corridor_LD_ScareSpot2 = {length = 1.7, windows = {
            {0.05, 1.69, "scene_e4_bird_shelf"},
        }},
        E4_3A_Corridor_LD_ScareSpot3_WindowClose = {length = 3.873, windows = {
            {0.6, 3.76, "scene_e4_bird_stuck"},
        }},
        E4_3A_Corridor_LD_ScareSpot3_WindowOpen = {length = 3.635, windows = {
            {1.75, 3.53, "scene_e4_bird_free"},
        }},
        E4_3B_Garage_LD_DavidRestoreFuseBox_IGE = {length = 27.713, ambient = 1, windows = {
            {6.2, 11.8, "scene_e4_fuse"},
            {14, 18.3, "scene_e4_power"},
            {19.05, 24.7, "scene_e4_david_returns"},
        }},
        E4_3B_Garage_LD_EntersGarage_RTC = {length = 14.541, windows = {
            {0.5, 4.2, "scene_e4_garage"},
            {10.3, 14.2, "scene_e4_garage_lockers"},
        }},
        E4_3B_Garage_LD_Locker02_FindFiles = {length = 14.913, windows = {
            {2.25, 9.82, "scene_e4_files"},
        }},
        E4_3B_Garage_LD_Locker02_TakeWithCrowbar = {length = 5.986, windows = {
            {4.53, 5.96, "scene_e4_crowbar"},
        }},
        E4_3B_Garage_LD_Locker02_TakeWithKey = {length = 4.613, windows = {
            {0.1, 2.67, "scene_e4_key"},
        }},
        E4_3B_Garage_LD_Nest_Photo = {length = 10.643, windows = {
            {0.4, 3.3, "scene_e4_nest"},
        }},
        E4_3B_LivingRoom_LD_BayWindow_Interact01 = {length = 3.318, windows = {
            {0.35, 3.19, "scene_e4_patio_out"},
        }},
        E4_3B_LivingRoom_LD_BayWindow_Interact02 = {length = 3.804, windows = {
            {0.38, 3.63, "scene_e4_patio_in"},
        }},
        E4_3B_LivingRoom_LD_DavidLeavesWithCar_IGE = {length = 7.966, ambient = 1, windows = {
            {0.7, 4.36, "scene_e4_drive_away"},
        }},
        E4_3B_LivingRoom_LD_Extraction_RTCKateAlive = {length = 8.702, windows = {
            {5.9, 8.5, "scene_e4_hospital_leave"},
        }},
        E4_3B_LivingRoom_LD_Extraction_RTCNathan_End = {length = 11.204, windows = {
            {8.86, 11.15, "scene_e4_leave_house"},
        }},
        E4_3B_LivingRoom_LD_InsertionDavidLeaving_RTC = {length = 43.36, windows = {
            {0.8, 7.1, "scene_e4_david_stairs"},
            {8, 13.2, "scene_e4_david_board"},
            {37.1, 43, "scene_e4_david_leaves"},
        }},
        E4_3B_LivingRoom_LD_Stool_ZenEnd = {length = 3.05, windows = {
            {0.4, 2.96, "scene_e4_from_stool"},
        }},
        E4_3B_LivingRoom_LD_Stool_ZenLoop = {length = 36.162, loop = true, after_first_loop = true, windows = {
            {8.25, 14.7, "scene_e4_kitchen"},
        }},
        E4_3B_LivingRoom_LD_Stool_ZenStart = {length = 5.945, windows = {
            {0.6, 5.6, "scene_e4_stool"},
        }},
        E4_3C_ChloeRoom_LD_AskChloeHelp_FrankAlive = {length = 19.272, windows = {
            {12.9, 19, "scene_e4_search_map"},
        }},
        E4_3C_ChloeRoom_LD_AskChloeHelp_FrankDead = {length = 11.3, windows = {
            {8.65, 11.18, "scene_e4_search_alone"},
        }},
        E4_3C_ChloeRoom_LD_ChloeCheeredUp = {length = 111.872, windows = {
            {35.21, 37.49, "scene_e4_closer"},
            {48.2, 50.4, "scene_e4_downcast"},
            {98.3, 101, "scene_e4_cheer"},
            {103.2, 109.2, "scene_e4_cheer_desk"},
        }},
        E4_3C_ChloeRoom_LD_DarkRoomDiscovered = {length = 85.057, windows = {
            {0.4, 2.7, "scene_e4_match"},
            {8.8, 13.45, "scene_e4_match_desk"},
            {25.5, 28.15, "scene_e4_match_look"},
            {81.85, 84.8, "scene_e4_map_left"},
        }},
        E4_3C_ChloeRoom_LD_Insertion_FrankAlive = {length = 33.584, windows = {
            {0.7, 8.35, "scene_e4_board"},
            {8.75, 14.18, "scene_e4_board_bed"},
            {17.4, 19.86, "scene_e4_board_turn"},
        }},
        E4_3C_ChloeRoom_LD_Insertion_FrankDead = {length = 54.253, windows = {
            {0.8, 8.5, "scene_e4_board_after"},
            {14.2, 21.2, "scene_e4_board_alone"},
            {33.2, 38.75, "scene_e4_board_bend"},
            {47.4, 53.95, "scene_e4_board_away"},
        }},
        E4_3E_Hospital_LD_Chair_ZenEnd = {length = 3.344, windows = {
            {0.38, 3.24, "scene_e4_from_chair"},
        }},
        E4_3E_Hospital_LD_Chair_ZenLoop = {length = 42.654, loop = true, after_first_loop = true, windows = {
            {5.7, 11.5, "scene_e4_bedside_frame"},
            {12.5, 21.2, "scene_e4_hospital_rest"},
        }},
        E4_3E_Hospital_LD_Chair_ZenStart = {length = 5.194, windows = {
            {0.5, 4.9, "scene_e4_hospital_sit"},
        }},
        E4_3E_Hospital_LD_Extraction = {length = 25.125, windows = {
            {0.42, 4.43, "scene_e4_hospital_door"},
            {21.5, 24.8, "scene_e4_hospital_end"},
        }},
        E4_3E_Hospital_LD_Insertion = {length = 199.118, windows = {
            {0.4, 2.7, "scene_e4_hospital"},
            {60.5, 67.3, "scene_e4_waiting"},
            {68, 74.87, "scene_e4_kate"},
            {75.16, 78.31, "scene_e4_kate_max"},
            {81.2, 82.88, "scene_e4_hug"},
            {143.81, 145.95, "scene_e4_sketches"},
        }},
        E4_4A_Beach_LD_BadEnding_Leaving = {length = 6.725, windows = {
            {0.6, 6.32, "scene_e4_truck_leaves"},
        }},
        E4_4A_Beach_LD_DialTruck_Gun = {length = 79.054, windows = {
            {22.55, 24.85, "scene_e4_truck_gun"},
            {60.3, 67.1, "scene_e4_truck_out"},
            {69, 77, "scene_e4_beach_max"},
        }},
        E4_4A_Beach_LD_DialTruck_NoGun = {length = 81.574, windows = {
            {63.6, 70.5, "scene_e4_truck_out_alt"},
            {72, 80, "scene_e4_beach_max_alt"},
        }},
        E4_4A_Beach_LD_FrankDead = {length = 42.524, windows = {
            {22.65, 29.4, "scene_e4_search_frank"},
            {29.97, 32.26, "scene_e4_found_code"},
            {38.4, 42.2, "scene_e4_walk_away"},
        }},
        E4_4A_Beach_LD_FrankHurt = {length = 41.337, windows = {
            {16.18, 20.64, "scene_e4_give_paper"},
            {33.5, 41, "scene_e4_limp"},
        }},
        E4_4A_Beach_LD_FrankHurt_Knife = {length = 35.078, windows = {
            {9.2, 12.55, "scene_e4_give_paper_knife"},
            {27.5, 34.8, "scene_e4_limp_knife"},
        }},
        E4_4A_Beach_LD_Insertion = {length = 21.062, windows = {
            {1.6, 7.8, "scene_e4_beach_again"},
            {8, 14, "scene_e4_beach_tape"},
            {15.2, 20.7, "scene_e4_rv"},
        }},
        E4_4A_Beach_LD_MaxKnocks = {length = 28.037, windows = {
            {1, 6, "scene_e4_knock"},
            {6.6, 13.4, "scene_e4_knock_door"},
        }},
        E4_4A_Beach_LD_MaxKnocks_Alternate = {length = 10.398, windows = {
            {1, 8.3, "scene_e4_approach"},
        }},
        E4_4A_Beach_LD_Negotiation_Begin = {length = 24.429, resume_after_rewind = true, windows = {
            {3.75, 10.05, "scene_e4_knock_again"},
        }},
        E4_4A_Beach_LD_Negotiation_DontGiveMoney = {length = 32.187, windows = {
            {22.7, 25.7, "scene_e4_no_payment"},
        }},
        E4_4A_Beach_LD_Negotiation_FrankCloseDoor = {length = 13.127, windows = {
            {3.32, 11.38, "scene_e4_close_door"},
        }},
        E4_4A_Beach_LD_Negotiation_GiveMoney = {length = 40.576, windows = {
            {2, 9.3, "scene_e4_pay"},
            {31.4, 34.24, "scene_e4_lower_eyes"},
        }},
        E4_4A_Beach_LD_Negotiation_ThrowGun = {length = 3.254, windows = {
            {0.4, 3.1, "scene_e4_throw_aside"},
        }},
        E4_4A_Beach_LD_PickupGun = {length = 4.333, windows = {
            {0.6, 4.1, "scene_e4_recover"},
        }},
        E4_4A_Beach_LD_RageBattle = {length = 21.808, windows = {
            {3.85, 7.65, "scene_e4_battle"},
            {11.91, 15.99, "scene_e4_scuffle"},
        }},
        E4_4A_Beach_LD_RageBattle_Dog = {length = 11.058, freeze = "scene_e4_battle_freeze", windows = {
            {3.79, 6.85, "scene_e4_battle_dog"},
            {8.04, 10.98, "scene_e4_battle_lunge"},
        }},
        E4_4A_Beach_LD_RageBattle_NoGun = {length = 19.298, windows = {
            {3.06, 6.39, "scene_e4_scuffle_start"},
            {14.81, 19, "scene_e4_scuffle_knife"},
        }},
        E4_4A_Beach_LD_RageBattle_NoGun_Dog = {length = 15.657, freeze = "scene_e4_battle_freeze", windows = {
            {3.18, 6.51, "scene_e4_scuffle_start_dog"},
            {12.2, 15.61, "scene_e4_scuffle_dog"},
        }},
        E4_4A_Beach_LD_RageDog = {length = 49.905, windows = {
            {2.8, 5.63, "scene_e4_shove_dog"},
            {7.07, 9.95, "scene_e4_charge_dog"},
            {17.06, 24.45, "scene_e4_shots_dog"},
            {25.6, 31.9, "scene_e4_blood_dog"},
            {32.6, 37.57, "scene_e4_shock_dog"},
        }},
        E4_4A_Beach_LD_RageGun = {length = 49.495, windows = {
            {2.8, 5.66, "scene_e4_shove_gun"},
            {7.03, 9.84, "scene_e4_charge_gun"},
            {14.9, 22.36, "scene_e4_shots_gun"},
            {25.3, 31.7, "scene_e4_blood_gun"},
            {32.4, 37.17, "scene_e4_shock_gun"},
        }},
        E4_4A_Beach_LD_RageGunV2 = {length = 15.419, windows = {
            {3.85, 6.91, "scene_e4_shove_leg"},
            {8.66, 12.58, "scene_e4_wound"},
        }},
        E4_4A_Beach_LD_RageKnife = {length = 18.62, windows = {
            {4.9, 8.33, "scene_e4_shove_knife"},
            {10.13, 13.87, "scene_e4_wound_alt"},
        }},
        E4_4A_Beach_LD_RageRachel = {length = 16.116, windows = {
            {13.15, 15.95, "scene_e4_argument"},
        }},
        E4_4A_Beach_LD_Success = {length = 27.119, windows = {
            {5.8, 9.75, "scene_e4_ledger"},
            {21.1, 26.8, "scene_e4_hand_book"},
        }},
        E4_4A_Beach_LD_Success_End = {length = 20.873, windows = {
            {10.6, 18.9, "scene_e4_peace"},
        }},
        E4_4A_Beach_LD_Success_GiveBackGun = {length = 8.03, windows = {
            {2.65, 7.77, "scene_e4_return_gun"},
        }},
        E4_4A_Beach_LD_Whales_Photo = {length = 9.65, windows = {
            {1.2, 8.3, "scene_e4_whale_photo"},
        }},
        E4_5A_Corridor_LD_BigFoot_Photo = {length = 9.111, windows = {
            {4.7, 8.8, "scene_e4_bigfoot"},
        }},
        E4_5A_Corridor_LD_Confrontation = {length = 55.544, windows = {
            {11.8, 15.2, "scene_e4_handover"},
            {20.64, 22.32, "scene_e4_nathan"},
            {25.12, 27.04, "scene_e4_step"},
            {31.82, 35.49, "scene_e4_rush"},
            {40.16, 45.94, "scene_e4_knockdown"},
            {48.16, 50.62, "scene_e4_skid"},
        }},
        E4_5A_Corridor_LD_Extraction = {length = 4.683, windows = {
            {0.5, 4.4, "scene_e4_leave_dorm"},
        }},
        E4_5A_Corridor_LD_Insertion = {length = 25.558, windows = {
            {0.45, 4.15, "scene_e4_boys"},
        }},
        E4_5A_Corridor_LD_LetNathanGetBeat = {length = 48.718, windows = {
            {8.75, 14.7, "scene_e4_beating"},
            {24.9, 27.15, "scene_e4_pull_off"},
            {30.92, 34.2, "scene_e4_curl"},
            {38.65, 41.8, "scene_e4_pickup"},
            {44.45, 48.4, "scene_e4_look_back"},
        }},
        E4_5A_Corridor_LD_PreventNathanFromBeat = {length = 22.209, windows = {
            {2.45, 6.8, "scene_e4_stop"},
            {11.2, 14.34, "scene_e4_up"},
            {19.9, 22.1, "scene_e4_flee"},
        }},
        E4_5A_Corridor_LD_RoomEnter = {length = 23.654, windows = {
            {0.6, 6.8, "scene_e4_break_in"},
            {8.4, 14.1, "scene_e4_lock"},
            {16.4, 22.9, "scene_e4_dark"},
        }},
        E4_5A_Corridor_LD_RoomEnter2 = {length = 4.734, windows = {
            {0.5, 4.4, "scene_e4_reenter"},
        }},
        E4_5A_Corridor_LD_RoomExit = {length = 4.734, windows = {
            {0.5, 4.4, "scene_e4_exit_room"},
        }},
        E4_5A_NathanRoom_LD_CouchMarks_Look = {length = 9.09, windows = {
            {5, 8.8, "scene_e4_scratches"},
        }},
        E4_5A_NathanRoom_LD_Telephone = {length = 13.622, windows = {
            {2.3, 7.9, "scene_e4_phone"},
        }},
        E4_5B_CampusB_LD_BirdGrave_Photo = {length = 13.056, windows = {
            {6.6, 12.7, "scene_e4_cairn"},
        }},
        E4_5B_CampusB_LD_CHSquirrelF_Transition = {length = 11.506, ambient = 1, windows = {
            {6.4, 9.25, "scene_e4_pair"},
        }},
        E4_5B_CampusB_LD_CHSquirrelM_Interact01 = {length = 10.241, windows = {
            {0.5, 3.8, "scene_e4_bait"},
        }},
        E4_5B_CampusB_LD_CHSquirrelM_Photo = {length = 10.492, windows = {
            {1, 8, "scene_e4_squirrel_photo"},
        }},
        E4_5B_CampusB_LD_Drone_ZenEnd = {length = 6.423, windows = {
            {2.3, 6.17, "scene_e4_drone_end"},
        }},
        E4_5B_CampusB_LD_Drone_ZenLoop = {length = 38.105, loop = true, windows = {
            {1.16, 7.66, "scene_e4_drone_trees"},
            {8, 14, "scene_e4_drone_paths"},
            {15.82, 21.13, "scene_e4_drone_tree"},
            {21.5, 26.01, "scene_e4_drone_skateboard"},
            {27.8, 33.72, "scene_e4_drone_bench"},
            {35.9, 37.88, "scene_e4_drone_brooke"},
        }},
        E4_5B_CampusB_LD_Drone_ZenStart = {length = 5.875, windows = {
            {1.05, 5.68, "scene_e4_tablet"},
        }},
        E4_5B_CampusB_LD_Extraction = {length = 27.561, windows = {
            {0.5, 7.1, "scene_e4_justin"},
            {21.6, 27.2, "scene_e4_dorm"},
        }},
        E4_5B_CampusB_LD_ExtractionBis = {length = 26.307, windows = {
            {4.2, 6.12, "scene_e4_meet_chloe"},
            {20.4, 25.9, "scene_e4_dorm_bis"},
        }},
        E4_5B_CampusB_LD_Insertion = {length = 141.564, windows = {
            {1, 7.8, "scene_e4_courtyard"},
            {10.43, 17.1, "scene_e4_ball"},
            {19.92, 23.72, "scene_e4_student_tree"},
            {24.23, 29.3, "scene_e4_bench"},
            {29.5, 33.6, "scene_e4_teacher"},
            {116.12, 118.48, "scene_e4_jefferson_leaves"},
            {138.6, 141.25, "scene_e4_part"},
        }},
        E4_5B_CampusB_LD_SamuelSquirrel = {length = 11.881, windows = {
            {0.7, 5.8, "scene_e4_feed"},
            {6.2, 11.5, "scene_e4_throw"},
        }},
        E4_5C_CampusA_LD_Insertion = {length = 104.33, windows = {
            {0.45, 2.9, "scene_e4_campus"},
            {21.9, 24.3, "scene_e4_warren_shoulder"},
            {52.1, 54.95, "scene_e4_warren_bruise"},
            {68.17, 73.62, "scene_e4_warren_leaves"},
            {91.65, 94.25, "scene_e4_check_phone"},
            {99.4, 104, "scene_e4_phone_sky"},
        }},
        E4_6A_DarkRoom_LD_Cupboard02_Interact01 = {length = 83.358, windows = {
            {1.15, 7.96, "scene_e4_red"},
            {8.11, 13.87, "scene_e4_names"},
            {18.06, 20.1, "scene_e4_stack"},
            {29.77, 32.36, "scene_e4_kate_file"},
            {46.82, 50.57, "scene_e4_rachel_file"},
            {59.38, 62.98, "scene_e4_together"},
            {79.55, 83.15, "scene_e4_flee_studio"},
        }},
        E4_6A_DarkRoom_LD_ReinforcedDoorOpened_RTC = {length = 29.165, windows = {
            {4.16, 9.69, "scene_e4_wheel"},
            {11.85, 17.49, "scene_e4_stores"},
            {24.52, 28.91, "scene_e4_bunker"},
        }},
        E4_6A_OldFarm_LD_BarnDoor_Interact01 = {length = 67.31, windows = {
            {0.7, 9.85, "scene_e4_sheet"},
            {14.1, 17.74, "scene_e4_sunbeams"},
            {30.11, 33.47, "scene_e4_chest"},
            {35.95, 38.13, "scene_e4_join"},
            {63, 67.07, "scene_e4_split"},
        }},
        E4_6A_OldFarm_LD_BarnEntrance_Interact01 = {length = 4.462, windows = {
            {0.46, 4.23, "scene_e4_barn_back"},
        }},
        E4_6A_OldFarm_LD_BarnEntrance_Interact02 = {length = 4.142, windows = {
            {0.45, 3.98, "scene_e4_barn_out"},
        }},
        E4_6A_OldFarm_LD_Bird01_Photo = {length = 7.01, windows = {
            {0.66, 6.73, "scene_e4_bird_photo"},
        }},
        E4_6A_OldFarm_LD_BirdRun_IGE = {length = 11.693, ambient = 3, windows = {
            {5.62, 8.48, "scene_e4_bird_flies"},
        }},
        E4_6A_OldFarm_LD_Climb1stFloor_RTC = {length = 19.012, windows = {
            {7.9, 12.49, "scene_e4_boost"},
        }},
        E4_6A_OldFarm_LD_Climb1stFloor_RTC02 = {length = 12.632, windows = {
            {3.75, 10.96, "scene_e4_boost_again"},
        }},
        E4_6A_OldFarm_LD_DiscoveredTrapdoor_RTC = {length = 20.474, windows = {
            {0.8, 6.3, "scene_e4_straw_hatch"},
            {7.2, 12.05, "scene_e4_hidden"},
        }},
        E4_6A_OldFarm_LD_Extraction = {length = 15.381, windows = {
            {2.8, 8.6, "scene_e4_barn_run_to_truck"},
            {9.3, 15.18, "scene_e4_barn_drive_off"},
        }},
        E4_6A_OldFarm_LD_Hatch02_Interact02 = {length = 34.315, windows = {
            {4.9, 9.46, "scene_e4_lift"},
            {14, 16.45, "scene_e4_stairs"},
            {27.54, 34.06, "scene_e4_descent"},
        }},
        E4_6A_OldFarm_LD_Hook01_Interact01 = {length = 4.57, windows = {
            {0.65, 4.39, "scene_e4_lower_hook"},
        }},
        E4_6A_OldFarm_LD_Hook01_Interact02 = {length = 15.328, windows = {
            {8.55, 11.19, "scene_e4_hook_below"},
        }},
        E4_6A_OldFarm_LD_Hook02_Interact01 = {length = 7.908, windows = {
            {1.6, 7.7, "scene_e4_top_hook"},
        }},
        E4_6A_OldFarm_LD_Hook02_Interact02 = {length = 9.236, windows = {
            {0.23, 1.99, "scene_e4_tug"},
        }},
        E4_6A_OldFarm_LD_Insertion = {length = 51.303, windows = {
            {2, 9.7, "scene_e4_dirt_road"},
            {10, 18.9, "scene_e4_barn"},
            {30.86, 35.3, "scene_e4_tracks"},
            {47, 51, "scene_e4_barn_lock"},
        }},
        E4_6A_OldFarm_LD_Jump1stFloor_RTC = {length = 3.628, windows = {
            {0.46, 3.48, "scene_e4_jump_platform"},
        }},
        E4_6A_OldFarm_LD_JumpGround_RTC = {length = 3.415, windows = {
            {0.48, 3.27, "scene_e4_jump_down"},
        }},
        E4_6A_OldFarm_LD_OldMotor2_Interact01 = {length = 6.61, windows = {
            {0.6, 6.39, "scene_e4_loft"},
        }},
        E4_6A_OldFarm_LD_OldMotor_Interact01 = {length = 6.426, windows = {
            {0.74, 6.27, "scene_e4_pull_motor"},
        }},
        E4_6A_OldFarm_LD_OldMotor_Interact02 = {length = 3.671, windows = {
            {0.54, 3.56, "scene_e4_pull_again"},
        }},
        E4_6A_OldFarm_LD_Owl_Photo = {length = 8.141, windows = {
            {1.06, 7.99, "scene_e4_owl_photo"},
        }},
        E4_6A_OldFarm_LD_Padlock_Interact02 = {length = 8.344, windows = {
            {5.62, 8.19, "scene_e4_stuck"},
        }},
        E4_6A_OldFarm_LD_PushOldMotorGood_RTC = {length = 13.12, windows = {
            {0.7, 6.03, "scene_e4_heave"},
            {6.14, 9.62, "scene_e4_kick"},
            {9.84, 12.99, "scene_e4_lock_snaps"},
        }},
        E4_6A_OldFarm_LD_PushOldMotorRightFail01_RTC = {length = 12.174, windows = {
            {1.55, 7.48, "scene_e4_push_free"},
            {10.24, 12.08, "scene_e4_motor_falls"},
        }},
        E4_6A_OldFarm_LD_PushOldMotorRightFail02_RTC = {length = 13.507, windows = {
            {1.54, 7.5, "scene_e4_push_tied"},
            {10.21, 13.3, "scene_e4_motor_hangs"},
        }},
        E4_6A_OldFarm_LD_RustyPlank01_Interact01 = {length = 5.377, windows = {
            {0.43, 2.52, "scene_e4_floor_straw"},
        }},
        E4_6A_OldFarm_LD_RustyPlank02_Interact01 = {length = 5.377, windows = {
            {0.43, 2.52, "scene_e4_straw_more"},
        }},
        E4_6A_OldFarm_LD_RustyPlank03_Interact01 = {length = 5.16, windows = {
            {1.18, 4.97, "scene_e4_straw_empty"},
        }},
        E4_6A_OldFarm_LD_Squirrel2Run_IGE = {length = 6.363, ambient = 2, windows = {
            {3.76, 6.12, "scene_e4_squirrel_darts"},
        }},
        E4_6A_OldFarm_LD_SquirrelRun_IGE = {length = 18.393, ambient = 1, windows = {
            {4.26, 7.17, "scene_e4_squirrel_tree"},
        }},
        E4_6A_OldFarm_LD_WoodenPlank_Interact01 = {length = 4.91, windows = {
            {0.42, 2.72, "scene_e4_wood"},
        }},
        E4_7A_Junkyard_LD_Insertion = {length = 125.888, windows = {
            {3.15, 8.85, "scene_e4_grave_arrival"},
            {9.58, 12.19, "scene_e4_grave_run"},
            {18.3, 27.3, "scene_e4_grave_chase"},
            {31.1, 32.8, "scene_e4_grave_dig"},
            {34.94, 37.41, "scene_e4_grave_help"},
            {40.55, 42.6, "scene_e4_grave_peer"},
            {44.05, 46.73, "scene_e4_grave_reach"},
            {56.65, 62.42, "scene_e4_grave_retreat"},
            {107.9, 114.95, "scene_e4_grave_doe"},
            {116.2, 125.69, "scene_e4_grave_fade"},
        }},
        E4_8B_Cloakroom_LD_StellaStopsMax = {length = 6.002, windows = {
            {4.38, 5.95, "scene_e4_party_stella"},
        }},
        E4_8B_Extraction_LD_JeffersonSpeech_RTC = {length = 118.734, windows = {
            {0.45, 4.91, "scene_e4_party_stage"},
            {18.59, 20.6, "scene_e4_party_audience"},
            {27.75, 29.72, "scene_e4_party_tug"},
            {60.13, 65.48, "scene_e4_party_award"},
            {97.71, 100.18, "scene_e4_party_face_teacher"},
            {109.11, 111.58, "scene_e4_party_rejoin"},
        }},
        E4_8B_MenToilets_LD_Collectible_Justin = {length = 12.982, windows = {
            {5.9, 12.78, "scene_e4_party_justin"},
        }},
        E4_8B_Pool_LD_AlyssaFall = {length = 20.767, ambient = 1, windows = {
            {0.43, 3.18, "scene_e4_party_splash"},
            {13.55, 20.57, "scene_e4_party_climb"},
        }},
        E4_8B_Pool_LD_AlyssaWarned_RTC = {length = 13.382, windows = {
            {3.17, 5.32, "scene_e4_party_dodge"},
        }},
        E4_8B_Pool_LD_CourtneyDoesntCare_RTC = {length = 31.81, windows = {
            {27.23, 31.61, "scene_e4_party_courtney_snub"},
        }},
        E4_8B_Pool_LD_CourtneyHelps_RTC = {length = 66.278, windows = {
            {32.66, 35.81, "scene_e4_party_escort"},
            {56.57, 61.05, "scene_e4_party_accepted"},
            {61.4, 66.08, "scene_e4_party_sarah"},
        }},
        E4_8B_Pool_LD_CourtneySacks_RTC = {length = 73.874, windows = {
            {37.19, 39.4, "scene_e4_party_list"},
            {65.34, 73.67, "scene_e4_party_caught"},
        }},
        E4_8B_Pool_LD_TwoMoons_Photo = {length = 10.649, windows = {
            {1.66, 6, "scene_e4_party_moons_photo"},
            {6.24, 10.45, "scene_e4_party_moons_print"},
        }},
        E4_8B_Pool_LD_VIPKeeper_Speak = {length = 24.542, windows = {
            {22.06, 24.34, "scene_e4_party_refused"},
        }},
        E4_8B_SwimPool_LD_EntranceCurtain_Interact02 = {length = 40.358, windows = {
            {0.45, 4.71, "scene_e4_party_entrance"},
            {7.76, 9.43, "scene_e4_party_dive"},
            {12.7, 16.03, "scene_e4_party_dj"},
            {18.8, 22.59, "scene_e4_party_beams"},
            {26.46, 30.83, "scene_e4_party_spiral"},
            {33.97, 40.16, "scene_e4_party_dancing"},
        }},
        E4_8B_SwimPool_LD_GuysWalkToMax_IGE = {length = 7.55, freeze = "scene_e4_party_freeze", freeze_during = true, windows = {
            {1.35, 5.25, "scene_e4_party_approach"},
        }},
        E4_8B_SwimPool_LD_Insertion = {length = 13.585, windows = {
            {0.15, 3.85, "scene_e4_party_queue"},
            {6.88, 8.48, "scene_e4_party_wait"},
        }},
        E4_8B_SwimPool_LD_InsertionLeavingCloakRoom = {length = 4.934, windows = {
            {0.48, 4.73, "scene_e4_party_return"},
        }},
        E4_8B_SwimPool_LD_LineDrum_Interact01 = {length = 24.489, windows = {
            {0.5, 4.21, "scene_e4_party_reel"},
            {4.38, 8.08, "scene_e4_party_speaker"},
            {14.4, 17.4, "scene_e4_party_peek"},
            {18.43, 21.6, "scene_e4_party_path"},
        }},
        E4_8B_SwimPool_LD_MenToiletsDoor_Interact01 = {length = 5.07, windows = {
            {0.4, 4.87, "scene_e4_party_toilets"},
        }},
        E4_8B_SwimPool_LD_MenToiletsDoor_Interact02 = {length = 5.457, windows = {
            {0.43, 5.26, "scene_e4_party_back_pool"},
        }},
        E4_8B_SwimPool_LD_VIPBackCurtain_Interact01 = {length = 4.811, windows = {
            {0.4, 4.61, "scene_e4_party_vip_back"},
        }},
        E4_8B_SwimPool_LD_VIPFrontCurtain_Interact03 = {length = 5.591, windows = {
            {0.4, 5.39, "scene_e4_party_vip_front"},
        }},
        E4_8B_SwimPool_LD_VIPFrontCurtain_Interact04 = {length = 4.43, windows = {
            {0.4, 4.23, "scene_e4_party_vip_out"},
        }},
        E4_8B_VIP_LD_JeffersonArrival = {length = 59.978, windows = {
            {16.75, 19.51, "scene_e4_party_teacher"},
            {57.05, 59.78, "scene_e4_party_leave"},
        }},
        E4_8B_VIP_LD_MeetVictoria = {length = 8.922, windows = {
            {0.11, 1.86, "scene_e4_party_victoria"},
        }},
        E4_8B_VIP_LD_Victoria_MajorChoice_DontWarnVictoriaFoe = {length = 38.769, windows = {
            {25.47, 27.34, "scene_e4_party_foe_turn"},
            {30.9, 38.57, "scene_e4_party_foe_no_warning"},
        }},
        E4_8B_VIP_LD_Victoria_MajorChoice_DontWarnVictoriaFriend = {length = 47.186, windows = {
            {30.38, 33.23, "scene_e4_party_friend_eyes"},
            {39.25, 46.99, "scene_e4_party_friend_no_warning"},
        }},
        E4_8B_VIP_LD_Victoria_MajorChoice_WarnVictoriaFoe = {length = 111.111, windows = {
            {0.03, 2.52, "scene_e4_party_push"},
            {62.2, 65.23, "scene_e4_party_lean"},
            {103.35, 110.91, "scene_e4_party_foe_warning"},
        }},
        E4_8B_VIP_LD_Victoria_MajorChoice_WarnVictoriaFriend = {length = 118.915, windows = {
            {51.05, 53.35, "scene_e4_party_soften"},
            {106.66, 109.11, "scene_e4_party_part"},
            {111.05, 118.72, "scene_e4_party_friend_warning"},
        }},
        E4_8B_VIP_LD_Zen_ZenEnd = {length = 3.976, windows = {
            {0.45, 3.78, "scene_e4_party_zen_end"},
        }},
        E4_8B_VIP_LD_Zen_ZenLoop = {length = 38.988, loop = true, after_first_loop = true, windows = {
            {1.35, 7.85, "scene_e4_party_zen_max"},
            {11.52, 15.95, "scene_e4_party_zen_dancers"},
            {16.15, 19.91, "scene_e4_party_zen_bar"},
            {20.36, 23.91, "scene_e4_party_zen_sleep"},
            {24.2, 29.24, "scene_e4_party_zen_cup"},
            {30.34, 38.79, "scene_e4_party_zen_lights"},
        }},
        E4_8B_VIP_LD_Zen_ZenStart = {length = 4.787, windows = {
            {0.4, 4.59, "scene_e4_party_zen_sit"},
        }},
        E4_8B_VIP_LD_door_Interact01 = {length = 8.438, windows = {
            {5.21, 8.24, "scene_e4_party_call"},
        }},
        E4_8C_CampusPark_LD_GirlsLeaveToJunkyard_Bink = {length = 28.572, windows = {
            {2.64, 7.15, "scene_e4_party_message"},
            {17.91, 26.0, "scene_e4_party_threat"},
            {26.09, 28.37, "scene_e4_party_flee"},
        }},
        E4_8C_CampusPark_LD_WarrenSelfie_RTC = {length = 209.758, windows = {
            {4.25, 10.8, "scene_e4_party_lights"},
            {12.65, 17.85, "scene_e4_party_debris"},
            {18.3, 22.94, "scene_e4_party_poster"},
            {23.15, 26.69, "scene_e4_party_truck"},
            {54.97, 62.95, "scene_e4_party_skull"},
            {63.18, 68.55, "scene_e4_party_lap"},
            {71.75, 75.25, "scene_e4_party_exit"},
            {100.18, 105.42, "scene_e4_party_sky"},
            {148.38, 151.66, "scene_e4_party_arm"},
            {164.56, 166.84, "scene_e4_party_selfie"},
            {201.86, 209.56, "scene_e4_party_goodbye"},
        }},
        E4_9B_Junkyard_LD_ChloeWalk0_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk1_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk2_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk3_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk4_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk5_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk6_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk7_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk8_IGE = chloe_walk,
        E4_9B_Junkyard_LD_ChloeWalk9_IGE = chloe_walk,
        E4_9B_Junkyard_LD_Insertion = {length = 28.346, windows = {
            {2.15, 5.24, "scene_e4_night_puddle"},
            {12.95, 16.9, "scene_e4_night_tracks"},
            {17.1, 22.35, "scene_e4_night_mist"},
            {22.52, 28.15, "scene_e4_night_path"},
        }},
        E4_9B_Junkyard_LD_JeffReveal_ChloeArrives_RTC = {length = 4.288, windows = {
            {0.4, 4.09, "scene_e4_night_chloe_arrives"},
        }},
        E4_9B_Junkyard_LD_JeffReveal_MaxArrives_RTC = {length = 8.133, windows = {
            {0.4, 3.7, "scene_e4_night_max_arrives"},
        }},
        E4_9B_Junkyard_LD_JeffReveal_RTC = {length = 72.615, windows = {
            {0.35, 2.77, "scene_e4_night_kneel"},
            {9.56, 14.52, "scene_e4_night_body"},
            {16.94, 23.66, "scene_e4_night_rewind"},
            {27.55, 33.45, "scene_e4_night_shot"},
            {33.8, 40.5, "scene_e4_night_fall"},
            {46.85, 52.95, "scene_e4_night_still"},
            {53.42, 60.65, "scene_e4_night_man"},
            {61.5, 72.15, "scene_e4_night_jefferson"},
        }},
        E4_9B_Junkyard_LD_OwlOnFence_IGE = {length = 6.667, ambient = 3, windows = {
            {1.55, 5.92, "scene_e4_night_owl"},
        }},
        E4_9B_Junkyard_LD_RatFromBoatToRedCar_IGE = {length = 3.512, ambient = 2, cycle_gap = 12, windows = {
            {0.45, 3.35, "scene_e4_night_rat_car"},
        }},
        E4_9B_Junkyard_LD_RatFromRedCarToBoat_IGE = {length = 3.5, ambient = 2, cycle_gap = 12, windows = {
            {0.45, 3.36, "scene_e4_night_rat_boat"},
        }},
        E4_9B_Junkyard_LD_RatPathB_IGE = {length = 2.461, ambient = 2, windows = {
            {0.3, 2.38, "scene_e4_night_rat_run"},
        }},
    },
    groups = {},
    actions = {},
}
