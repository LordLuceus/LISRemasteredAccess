local M = {}

-- Only the two files on the desk are selectable after the cupboard
-- opens. Home can read the labels in full after the short discovery shot.
local binder_labels = " When Max opened the cupboard, the top row read \"DEANNA\", \"LUCY\", \"CAROL-ANN\", \"ASHLEY\", \"MEGAN\", \"ALEXIS\", \"BRITTANY\", \"KAYLA\"."
    .. " The row below read \"TYRA\", \"BEVERLY\", \"LULA\", \"SUZIE\", \"LYNN\", \"KELLY\", \"RACHEL\", \"KATE\", \"VICTORIA\"."

-- Empty fact lists are for scanner descriptions only. The picture, dialogue,
-- travel or timed scene reader owns the interaction itself.
M.fixed = {
    E4_1A_Beach_LD = {
        {"LiSInteractionActor_CHChloe_1", {"E4_1A_Beach_CHChloe_Look01_Triggered"},
            "Chloe's blond hair sweeps across her forehead. A blue tube shows above her green scarf. A red blanket covers her legs in the wheelchair beside Max."},
    },
    E4_2D_Garage_LD = {
        {"LiSInteractionActor_Bathroom_22", {"E4_2D_Garage_Bathroom_Look01_Triggered"},
            "On the door beside the corkboard, a yellow sign with black stripes reads \"DANGER ZONE BATHROOM AREA GAS MASK OPTIONAL\"."},
        {"LiSInteractionActor_Bracelet_27", {"E4_2D_Garage_bracelet_Look01_Triggered"},
            "A small black bracelet studded with spikes lies beside the keyboard."},
        {"LiSInteractionActor_CHChloe_1", {},
            "Chloe lies propped up against white pillows, with a blanket over her legs and a tube at her throat."},
        {"LiSInteractionActor_ChloeCHair_23", {"E4_2D_Garage_ChloeCHair_Look01_Triggered"},
            "Dark straps hang from the wheelchair's tall padded back. A ribbed hose with a blue tip curls across the empty seat."},
        {"LiSInteractionActor_Computer_7", {"E4_2D_Garage_Computer_Look01_Triggered"},
            "A widescreen monitor sits on a curved white desk, with a small controller reaching up in front of the screen."},
        {"LiSInteractionActor_CupWater_0", {"E4_2D_Garage_CupWater_Look01_Triggered"},
            "A plain cup with a bent straw stands beside the tissue box, close to Chloe's bed."},
        {"LiSInteractionActor_DvDPlayer_3", {"E4_2D_Garage_DvDPlayer_Look01_Triggered", "E4_2D_Garage_DvDPlayer_Look02_Triggered"},
            "A narrow disc tray and a blue display mark the DVD player just above the cabinet drawers."},
        {"LiSInteractionActor_E4Drawer04_5", {},
            "The right drawer of the black TV cabinet is under the teddy bear."},
        {"LiSInteractionActor_E4Drawer05_0", {},
            "The upper drawer is in the pale dresser by the window."},
        {"LiSInteractionActor_E4Drawer06_1", {},
            "The lower drawer is near the floor of the pale dresser by the window."},
        {"LiSInteractionActor_HeatLamp_6", {"E4_2D_Garage_HeatLamp_Look01_Triggered"},
            "A round metal grille covers the head of a tall, adjustable heat lamp beside a wooden chair."},
        {"LiSInteractionActor_Makeup_7", {"E4_2D_Garage_MakeUp_Look01_Triggered"},
            "Red nail polish, a pink tube and small bottles of makeup sit beside a framed photograph."},
        {"LiSInteractionActor_MedicalVentilator_3", {"E4_2D_Garage_MedicalVentilator_Look01_Triggered"},
            "A tube loops from the monitor beside the bed to the blue fitting at Chloe's throat."},
        {"LiSInteractionActor_MouthJoystick_23", {"E4_2D_Garage_MouthJoystick_Look01_Triggered"},
            "A tiny joystick on a long, bendable stem rises to mouth height in front of the screen."},
        {"LiSInteractionActor_PatientLifter_2", {"E4_2D_Garage_PatientLifter_Look01_Triggered"},
            "A wheeled lift beside the bed has a jointed arm with hooks at either end of a blue crossbar."},
        {"LiSInteractionActor_Perfusion_18", {"E4_2D_Garage_Perfusion_Look01_Triggered"},
            "A clear IV bag hangs from a slender metal pole next to Chloe's pillow."},
        {"LiSInteractionActor_PhotoChloeWilliam_1", {},
            "A black frame holds a small instant photo on the dresser by the window."},
        {"LiSInteractionActor_Pinboard_13", {"E4_2D_Garage_Pinboard_Look01_Triggered"},
            "A rainbow trails a blue star beneath \"MAKE A WISH\". Among the cards and photos, a yellow note says \"Hope\" in purple above a smiley face."},
        {"LiSInteractionActor_SnowDoe_26", {"E4_2D_Garage_SnowDoe_Look01_Triggered"},
            "A tiny brown doe stands alone under a glass dome on a dark blue base."},
        {"LiSInteractionActor_SnowGlobes_25", {"E4_2D_Garage_SnowGlobes_Look01_Triggered"},
            "Glass globes crowd the top of the TV cabinet. One holds a lighthouse, another a tiny skateboard balanced in midair."},
        {"LiSInteractionActor_Tissues_19", {},
            "A single tissue sticks up from a blue box marked \"Tissues\"."},
        {"LiSInteractionActor_ToyKitty_8", {"E4_2D_Garage_ToyKitty_Look01_Triggered"},
            "A toy hot dog with a squiggle of mustard stands beside a fluffy white teddy bear on the black cabinet."},
        {"LiSInteractionActor_Window_21", {"E4_2D_Garage_Window_Look01_Triggered"},
            "Through the half-raised blind, a large faded drawing leans against the picket fence. Beyond it, a red house catches the last sunlight."},
    },
    E4_2B_Garage_LD = {
        {"LiSInteractionActor_Bathroom_22", {"E4_2B_Garage_Bathroom_Look01_Triggered"},
            "On the door beside the corkboard, a yellow sign with black stripes reads \"DANGER ZONE BATHROOM AREA GAS MASK OPTIONAL\"."},
        {"LiSInteractionActor_Bracelet_27", {"E4_2B_Garage_bracelet_Look01_Triggered"},
            "A small black bracelet studded with spikes lies beside the keyboard."},
        {"LiSInteractionActor_CHChloe_1", {},
            "Chloe lies propped up against white pillows, with a blanket over her legs and a tube at her throat."},
        {"LiSInteractionActor_ChloeCHair_23", {"E4_2B_Garage_ChloeCHair_Look01_Triggered"},
            "Dark straps hang from the wheelchair's tall padded back. A ribbed hose with a blue tip curls across the empty seat."},
        {"LiSInteractionActor_Computer_0", {"E4_2B_Garage_Computer_Look01_Triggered"},
            "A widescreen monitor sits on a curved white desk, with a small controller reaching up in front of the screen."},
        {"LiSInteractionActor_E4Drawer04_5", {},
            "The right drawer of the black TV cabinet is under the teddy bear."},
        {"LiSInteractionActor_E4Drawer05_0", {},
            "The upper drawer is in the pale dresser by the window."},
        {"LiSInteractionActor_E4Drawer06_1", {},
            "The lower drawer is near the floor of the pale dresser by the window."},
        {"LiSInteractionActor_HeatLamp_6", {"E4_2B_Garage_HeatLamp_Look01_Triggered"},
            "A round metal grille covers the head of a tall, adjustable heat lamp beside a wooden chair."},
        {"LiSInteractionActor_Makeup_7", {"E4_2B_Garage_MakeUp_Look01_Triggered"},
            "Red nail polish, a pink tube and small bottles of makeup sit beside a framed photograph."},
        {"LiSInteractionActor_MedicalVentilator_3", {"E4_2B_Garage_MedicalVentilator_Look01_Triggered"},
            "A tube loops from the monitor beside the bed to the blue fitting at Chloe's throat."},
        {"LiSInteractionActor_MouthJoystick_23", {"E4_2B_Garage_MouthJoystick_Look01_Triggered"},
            "A tiny joystick on a long, bendable stem rises to mouth height in front of the screen."},
        {"LiSInteractionActor_PatientLifter_2", {"E4_2B_Garage_PatientLifter_Look01_Triggered"},
            "A wheeled lift beside the bed has a jointed arm with hooks at either end of a blue crossbar."},
        {"LiSInteractionActor_Perfusion_18", {"E4_2B_Garage_Perfusion_Look01_Triggered"},
            "A clear IV bag hangs from a slender metal pole next to Chloe's pillow."},
        {"LiSInteractionActor_PhotoAlbumbed_3", {},
            "The open album rests across the blanket between Max and Chloe."},
        {"LiSInteractionActor_PhotoChloeWilliam_0", {},
            "A black frame holds a small instant photo on the dresser by the window."},
        {"LiSInteractionActor_Pinboard_13", {"E4_2B_Garage_Pinboard_Look01_Triggered"},
            "A rainbow trails a blue star beneath \"MAKE A WISH\". Among the cards and photos, a yellow note says \"Hope\" in purple above a smiley face."},
        {"LiSInteractionActor_SickRoomDoor_4", {},
            "A pale door connects Chloe's bedroom to the living room. On the bedroom side, a black tag with a grinning white face hangs from the handle."},
        {"LiSInteractionActor_SnowDoe_26", {"E4_2B_Garage_SnowDoe_Look01_Triggered"},
            "A tiny brown doe stands alone under a glass dome on a dark blue base."},
        {"LiSInteractionActor_SnowGlobes_25", {"E4_2B_Garage_SnowGlobes_Look01_Triggered"},
            "Glass globes crowd the top of the TV cabinet. One holds a lighthouse, another a tiny skateboard balanced in midair."},
        {"LiSInteractionActor_ToyKitty_8", {"E4_2B_Garage_ToyKitty_Look01_Triggered"},
            "A toy hot dog with a squiggle of mustard stands beside a fluffy white teddy bear on the black cabinet."},
    },
    E4_2B_LivingRoom_LD = {
        {"LiSInteractionActor_Bills_12", {},
            "A sheet of figures lies with the household bills on the table."},
        {"LiSInteractionActor_CHWilliam_1", {},
            "William sits at the dining table, bent over papers beside a bowl of fruit."},
        {"LiSInteractionActor_CookieJar_1", {"E4_2B_LivingRoom_CookieJar_Look01_Triggered"},
            "Chocolate chip cookies fill a clear jar on the kitchen shelf beside a roll of paper towels."},
        {"LiSInteractionActor_EiffelTower_1", {"E4_2B_LivingRoom_EiffelTower_Look01_Triggered"},
            "A miniature Eiffel Tower stands beside a shaded lamp in the living room."},
        {"LiSInteractionActor_FoodCoupons_0", {},
            "A page of coupons rests on the kitchen counter by the window."},
        {"LiSInteractionActor_Graffiti_0", {"E4_2B_LivingRoom_Graffiti_Look01_Triggered"},
            "A tiny butterfly with outspread wings is drawn low on the brickwork beside the fireplace."},
        {"LiSInteractionActor_Keys_3", {"E4_2B_LivingRoom_Keys_Look01_Triggered"},
            "William's car keys rest on a closed book next to a vase of flowers."},
        {"LiSInteractionActor_Mail_17", {},
            "Envelopes and letters have piled up near the front door."},
        {"LiSInteractionActor_Mortgage_18", {},
            "A printed letter lies among the papers beside William at the dining table."},
        {"LiSInteractionActor_Newspaper02_11", {},
            "A photograph of a beached whale fills the front page of the newspaper."},
        {"LiSInteractionActor_OldTV_0", {"E4_2B_LivingRoom_OldTV_Look01_Triggered"},
            "A bulky gray tube TV sits on a low stand opposite the floral couch."},
        {"LiSInteractionActor_SaleFlyer_0", {},
            "A white flyer has \"GARAGE SALE!\" in big black letters over a drawing of a couch and lamp."},
    },
    E4_2B_Garden_LD = {
        {"LiSInteractionActor_Bird_2", {"E4_2B_Garden_Bird_Look01_Triggered"},
            "Small black-and-white birds lie dead in a trash can and on the grass beside it."},
        {"LiSInteractionActor_Drawing_3", {"E4_2B_Garden_Drawing_Look01_Triggered"},
            "A faded drawing faces Chloe's window. Two girls hold hands under a rainbow. A dolphin leaps from the waves beside the setting sun."},
        {"LiSInteractionActor_Grave_1", {"E4_2B_Garden_Grave_Look01_Triggered"},
            "A white paw print marks a small stone in the dirt. It reads \"Bongo 1999-2008\"."},
        {"LiSInteractionActor_HouseWall_2", {"E4_2B_Garden_House_Look01_Triggered"},
            "Fresh blue siding runs across the back of the house. White frames outline the windows and doors."},
        {"LiSInteractionActor_Swing_1", {"E4_2B_Garden_Swing_Look01_Triggered"},
            "The patch of lawn where the swing stood is bare."},
    },
    E4_2A_Corridor_LD = {
        {"LiSInteractionActor_ArcadiaBayPoster_61", {"E4_2A_Corridor_ArcadiaBayPoster_Look01_Triggered"},
            "An aerial photograph shows the town curving around the water, with wooded hills beyond. Spaced white letters below read \"ARCADIA BAY\"."},
        {"LiSInteractionActor_E4Window_8", {"E4_2A_Corridor_E4Window_Look01_Triggered"},
            "Through the landing window, power lines cross the view of neighboring houses."},
    },
    E4_2A_Bathroom_LD = {
        {"LiSInteractionActor_Mirror_41", {"E4_2A_Bathroom_Mirror_Look01_Triggered"},
            "Max faces her reflection in a tall mirror. The short brown bob and striped shirt are familiar."},
    },
    E4_2A_ChloeRoom_LD = {
        {"LiSInteractionActor_AuntLetter_5", {},
            "A folded letter lies among the packed boxes in Chloe's old room."},
        {"LiSInteractionActor_Box02_4", {"E4_2A_ChloeRoom_Box02_Look01_Triggered"},
            "A taped cardboard box on the floor is marked \"TOYS\"."},
        {"LiSInteractionActor_Box03_3", {"E4_2A_ChloeRoom_Box03_Look01_Triggered"},
            "The box marked \"SHOES\" sits on top of another near the radiator."},
        {"LiSInteractionActor_ChloeDoor_21", {"E4_2A_ChloeRoom_ChloeDoor_Look01_Triggered"},
            "The wood of Chloe's bedroom door is bare. The warning sign is gone."},
        {"LiSInteractionActor_Closet_24", {"E4_2A_ChloeRoom_Closet_Look01_Triggered", "E4_2A_ChloeRoom_Closet_Look02_Triggered"},
            "The closet's slatted wooden doors are shut. A bare bulb shines through the slats."},
        {"LiSInteractionActor_Crutches_0", {"E4_2A_ChloeRoom_Crutches_Look01_Triggered"},
            "A turquoise forearm crutch stands upright between the boxes in the corner."},
        {"LiSInteractionActor_E4Poster_0", {},
            "One corner of a blue butterfly poster hangs over the edge of an almost empty shelf beside the closet."},
        {"LiSInteractionActor_UncleLetter_0", {},
            "A sheet of paper lies among the boxes by the window."},
        {"LiSInteractionActor_ZenChloeRoom_1", {},
            "A low wooden cable spool stands on end beside the upright mattress."},
    },
    E4_2A_ParentsRoom_LD = {
        {"LiSInteractionActor_ashtray_0", {"E4_2A_ParentsRoom_ashtray_Look01_Triggered"},
            "There are cigarette ends in a pale ashtray beside Joyce's bedside lamp."},
        {"LiSInteractionActor_CHJoyce_3", {},
            "Joyce sits barefoot on the bed with an illustrated magazine open on her lap, her blond hair pinned up."},
        {"LiSInteractionActor_ChloePicture_2", {},
            "A photograph of Chloe rests by the bed."},
        {"LiSInteractionActor_DoctorLetter_6", {},
            "A printed letter lies on the open writing desk."},
        {"LiSInteractionActor_E4Drawer01_5", {},
            "A shallow drawer sits below the lamp on William's side of the bed."},
        {"LiSInteractionActor_E4Drawer02_3", {},
            "The drawer on Joyce's side is directly below the ashtray."},
        {"LiSInteractionActor_JoyceWilliamPicture_7", {},
            "A framed picture shows Joyce and William kissing in front of the Golden Gate Bridge."},
        {"LiSInteractionActor_ParentRoom_4", {},
            "A plain door on the landing opens into Joyce and William's bedroom."},
    },
    E4_3A_ChloeRoom_LD = {
        {"LiSInteractionActor_ashtray_18", {"E4_3A_ChloeRoom_AshTray_Look01_Triggered"},
            "A cigarette rests in a red ashtray marked \"OREGON\" on Chloe's desk."},
        {"LiSInteractionActor_BedSit_3", {},
            "Loose photos and papers cover the rumpled bed. A collage fills the wall between “JUST GOTTA LET GO” and “I CAN’T SLEEP”."},
        {"LiSInteractionActor_BrokenSnowDoe_1", {"E4_3A_ChloeRoom_BrokenSnowDoe_Look01_Triggered"},
            "The little doe's glass dome lies broken on a blue shelf below a red “WRONG WAY” sign."},
        {"LiSInteractionActor_ButterflyPicture_7", {},
            "Chloe's wallet peeks out of her jacket by the bedroom door. A drawing of her in a cap sits below “EVERYBODY LIES\nNO EXCEPTIONS”."},
        {"LiSInteractionActor_CashBox_15", {"E4_3A_ChloeRoom_CashBox_Look01_Triggered"},
            "A brown envelope marked \"Handicapped Fund\" lies on a shelf below the stereo."},
        {"LiSInteractionActor_CHChloe_0", {"E4_3A_ChloeRoom_CHChloe_Look01_Triggered"},
            "Blue-haired Chloe leans over the computer with her back to Max. Her tattooed arm is bare. A poster above the desk shows a woman in a space helmet beside the letters “NSFW”."},
        {"LiSInteractionActor_Clues_1", {"E4_3A_ChloeRoom_Clues_Look01_Triggered"},
            "A photo of Frank holding Rachel and another of her driving are pinned over a childhood drawing of a rainbow."},
        {"LiSInteractionActor_Coffecups_9", {"E4_3A_ChloeRoom_Coffecups_Look01_Triggered"},
            "A tall cup of black coffee and a smaller white cup sit on a stack of papers beside a dirty plate."},
        {"LiSInteractionActor_CrumbledPapers_24", {"E4_3A_ChloeRoom_CrumbledPapers_Look01_Triggered"},
            "A white wastebasket by the printer overflows with crumpled paper."},
        {"LiSInteractionActor_Gun_20", {"E4_3A_ChloeRoom_Gun_Look01_Triggered"},
            "Chloe's gun lies on the blue shelving by the bedroom door."},
        {"LiSInteractionActor_GunMagazine_28", {},
            "A magazine lies on an old suitcase under the American flag. Between the crossed-out height marks, black writing reads “SUCK IT”, “FUCK ALL”, “SHIT” and “LIFE”."},
        {"LiSInteractionActor_MagazineClipping_26", {},
            "The clipping lies among the loose papers on Chloe's bed."},
        {"LiSInteractionActor_PrintedEmail_29", {},
            "A printed message lies on the red seat by the door, below Chloe's jacket."},
        {"LiSInteractionActor_ShoeBox_17", {},
            "An open shoebox of pictures sits on the floor near the old TV."},
        {"LiSInteractionActor_SnowDoe_22", {"E4_3A_ChloeRoom_SnowDoe_Look01_Triggered"},
            "A tiny doe stands inside a glass globe on a blue shelf by the door. Above it is a red “WRONG WAY” sign."},
        {"LiSInteractionActor_ZenInsertion_4", {},
            "Loose photos and papers cover the rumpled bed. A collage fills the wall between “JUST GOTTA LET GO” and “I CAN’T SLEEP”."},
    },
    E4_3A_Corridor_LD = {
        {"LiSInteractionActor_ArcadiaBayPoster_35", {"E4_3A_Corridor_ArcadiaBayPoster_Look01_Triggered"},
            "An aerial photograph shows the town curving around the water, with wooded hills beyond. Spaced white letters below read \"ARCADIA BAY\"."},
        {"LiSInteractionActor_ParentsDoor_34", {"E4_3A_Corridor_ParentsDoor_Look01_Triggered"},
            "A closed white door beside the bookshelves leads to Joyce and David's room."},
    },
    E4_3A_Bathroom_LD = {
        {"LiSInteractionActor_HairDye_2", {},
            "Small bottles and tubes stand behind the glass doors above the sink."},
    },
    E4_3B_LivingRoom_LD = {
        {"LiSInteractionActor_BayWindow_1", {},
            "Sliding glass doors beside the dining table open onto the patio."},
        {"LiSInteractionActor_ButterflyDrawing_5", {"E4_3B_LivingRoom_ButterflyDrawing_Look01_Triggered"},
            "The bricks beside the fireplace are bare where Max drew the butterfly."},
        {"LiSInteractionActor_CookieJar_21", {"E4_3B_LivingRoom_CookieJar_Look01_Triggered"},
            "Coins and folded bills fill a jar on the kitchen shelf. An Eiffel Tower is drawn next to \"TRAVEL MONEY\"."},
        {"LiSInteractionActor_FamilyPictures_3", {},
            "Small snapshots are pinned together on a corkboard beside the kitchen doorway."},
        {"LiSInteractionActor_FridgeNote_17", {},
            "A handwritten note is fixed to the refrigerator door."},
        {"LiSInteractionActor_FrontDoor_4", {"E4_3B_LivingRoom_FrontDoor_Look01_Triggered"},
            "Daylight filters through the glass panes in the front door."},
        {"LiSInteractionActor_MotelList_1", {},
            "A small scrap of paper lies beside the telephone on the wooden chest."},
        {"LiSInteractionActor_Newspaper02_0", {},
            "A newspaper lies open on the dining table."},
        {"LiSInteractionActor_RestaurantBill_2", {},
            "A receipt lies beside the telephone and some loose change."},
        {"LiSInteractionActor_Stool_1", {},
            "A tall stool faces the breakfast counter, with crumbs scattered around a plate."},
        {"LiSInteractionActor_TornPhoto_14", {},
            "A badly crumpled wedding photo lies among used tissues on the low table."},
    },
    E4_3B_Garden_LD = {
        {"LiSInteractionActor_DeadBirds_0", {"E4_3B_Garden_DeadBirds_Look01_Triggered"},
            "Several small birds lie motionless in the grass, their pale wings splayed."},
        {"LiSInteractionActor_DeadBirdsBag_1", {"E4_3B_Garden_DeadBirdsBag_Look01_Triggered"},
            "Pale feathers stick out of a dark trash bag beside the house."},
        {"LiSInteractionActor_HouseWall_2", {"E4_3B_Garden_HouseWall_Look01_Triggered"},
            "Red streaks show through the old pale siding beside the patio door. The fresh blue paint Max saw here is gone."},
    },
    E4_3B_Garage_LD = {
        {"LiSInteractionActor_Box_4", {"E4_3B_Garage_Box_Look01_Triggered"},
            "An open cardboard box by the fan holds wedding keepsakes."},
        {"LiSInteractionActor_DavidsFolder_0", {"E4_3B_Garage_DavidsFolder_Look01_Triggered"},
            "Dark stains mark the files on David's workbench."},
        {"LiSInteractionActor_GunRack02_2", {"E4_3B_Garage_GunRack02_Look02_Triggered"},
            "A pair of bare pegs separates two dark revolvers from two silver pistols in David's glass cabinet."},
        {"LiSInteractionActor_Laptop02_0", {},
            "An envelope lies among the papers on the garage counter."},
        {"LiSInteractionActor_PrescottLink01_3", {},
            "A blue plan with fine white lines lies among David's papers."},
        {"LiSInteractionActor_PrescottLink02_4", {},
            "A short handwritten message fills the middle of a small sheet of paper."},
        {"LiSInteractionActor_Trash_1", {},
            "A ball of crumpled paper lies among the tools on the workbench."},
        {"LiSInteractionActor_VortexFlyer_3", {},
            "A red flyer on a wooden cart reads \"END OF THE WORLD PARTY\". A yellow meteor streaks toward Earth."},
        {"LiSInteractionActor_WilliamStuff_1", {"E4_3B_Garage_WilliamStuff_Look01_Triggered"},
            "High above the floor, a cardboard box is marked \"WILLIAM'S STUFF\"."},
    },
    E4_3E_Hospital_LD = {
        {"LiSInteractionActor_Balloons_21", {"E4_3E_Hospital_Balloons_Look01_Triggered"},
            "Three round balloons bob on strings above the bed. The pink one says \"Get Well\" and the others \"Get Well Soon!\""},
        {"LiSInteractionActor_Book_0", {"E4_3E_Hospital_Book_Look01_Triggered"},
            "A paperback with a blue umbrella on the cover lies by the drawing paper on the table between the chairs."},
        {"LiSInteractionActor_CatholicStuff_9", {"E4_3E_Hospital_CatholicStuff_Look01_Triggered"},
            "A small picture shows Jesus in red and blue robes pointing to a heart on his chest."},
        {"LiSInteractionActor_Chair_1", {},
            "A padded armchair by the window faces Kate across a low table."},
        {"LiSInteractionActor_CHKate_2", {"E4_3E_Hospital_CHKate_Look01_Triggered"},
            "Barefoot in mint-green pants, Kate sits with a sketchbook on her lap, her hair up in a loose bun."},
        {"LiSInteractionActor_FamilyPortrait_12", {},
            "A framed picture stands on the blue nightstand on the far side of the bed."},
        {"LiSInteractionActor_Flowers_6", {"E4_3E_Hospital_Flowers_Look01_Triggered"},
            "Yellow tulips fill a tall red vase by the monitor. On the wall, a cartoon hot dog lifts a bun. A drawing of children hangs beside it."},
        {"LiSInteractionActor_GetWellSoon_13", {},
            "A colorful card rests on the rolling tray at the foot of the bed."},
        {"LiSInteractionActor_KateDrawings_20", {},
            "Kate's cartoon sketches cover a sheet of paper on the low table."},
        {"LiSInteractionActor_WellsLetter_15", {},
            "A white letter lies beside the card on the rolling tray."},
    },
    E4_5B_CampusB_LD = {
        {"LiSInteractionActor_Altar_0", {"E4_5B_CampusB_Altar_Look01_Triggered"},
            "A portrait of Kate and a sunflower stand among the tributes. Around her name, messages read \"You will live in our hearts FOREVER\", \"Goodbye Kate\" and \"You'll be missed XOXO\"."},
        {"LiSInteractionActor_BirdGrave_0", {"E4_5B_CampusB_BirdGrave_Look01_Triggered"},
            "A broad flat stone balances on a crooked stack of smaller rocks in the grass."},
        {"LiSInteractionActor_BrokenWindow_1", {"E4_5B_CampusB_BrokenWindow_Look01_Triggered"},
            "A piece of cardboard covers a broken lower pane in one of the ground-floor windows."},
        {"LiSInteractionActor_CHBrooke_2", {"E4_5B_CampusB_CHBrooke_Look01_Triggered", "E4_5B_CampusB_CHBrooke_Look02_Triggered"},
            "In a yellow hoodie, dark shorts and red tights, Brooke looks down at a purple tablet."},
        {"LiSInteractionActor_CHChloe_0", {"E4_5B_CampusB_CHChloe_Look01_Triggered"},
            "Chloe, in her black jacket and knit cap, chats with Justin on the grass beside a red bench."},
        {"LiSInteractionActor_CHDaniel_7", {"E4_5B_CampusB_CHDaniel_Look01_Triggered"},
            [[Daniel sits against a tree, his knees drawn up. White graffiti on the trunk reads "Rachel owes ME MONEY" and "PAY UP BITCH".]]},
        {"LiSInteractionActor_CHGrant_1", {"E4_5B_CampusB_CHGrant_Look01_Triggered"},
            "Ms. Grant sits next to Samuel on a bench, leaning toward him as they talk."},
        {"LiSInteractionActor_CHJustin_3", {"E4_5B_CampusB_CHJustin_Look01_Triggered"},
            "Justin wears a red cap and glasses. He faces Chloe beside a skateboard left on the bench."},
        {"LiSInteractionActor_CHSamuel_1", {"E4_5B_CampusB_CHSamuel_Look01_Triggered"},
            "Samuel leans forward on the bench, purple gloves on his hands and a yellow box beside him."},
        {"LiSInteractionActor_CHSquirrelF_9", {"E4_5B_CampusB_CHSquirrelF_Look01_Triggered"},
            "A gray squirrel crouches in the long grass behind the low rope by the hedge."},
        {"LiSInteractionActor_CHZachary_6", {"E4_5B_CampusB_CHZachary_Look01_Triggered"},
            "Zachary is tossing a football back and forth across the lawn."},
        {"LiSInteractionActor_Drone_3", {},
            "A white box with a picture of a drone sits on the bench beside a purple backpack with a red heart."},
        {"LiSInteractionActor_FoodBox_0", {},
            "A small yellow box of food sits at the end of the bench beside Samuel."},
        {"LiSInteractionActor_Plaque_1", {"E4_5B_CampusB_Plaque_Look01_Triggered"},
            "Gold lettering on a dark plaque reads \"THE PRESCOTT DORMITORY\" and \"Donated by SEAN PRESCOTT and The Prescott Foundation, 1998\"."},
        {"LiSInteractionActor_PrincipalQuarterDoor_5", {"E4_5B_CampusB_PrincipalQuarterDoor_Look01_Triggered"},
            "A short flight of white steps leads up to double doors with brass handles."},
        {"LiSInteractionActor_SquirrelCouple_3", {"E4_5B_CampusB_SquirrelCouple_Look01_Triggered", "E4_5B_CampusB_SquirrelCouple_Look02_Triggered"},
            "Two gray squirrels sit upright facing each other on the grass, bushy tails raised and crumbs between them."},
        {"LiSInteractionActor_Totem_17", {"E4_5B_CampusB_Totem_Look01_Triggered"},
            "Faces are carved one above the other in the dark wooden pole. At the top, carved wings spread beneath a pair of large outlined eyes."},
    },
    E4_5A_Corridor_LD = {
        {"LiSInteractionActor_BigFoot_3", {},
            "Through the white window frame, dark footprints trail up a wooded slope."},
        {"LiSInteractionActor_BigfootPoster_4", {},
            "A football player in red and white stands under the words \"BIGFOOT STOMP!\" near room 110."},
        {"LiSInteractionActor_CatPicturesPoster_2", {},
            "A small white notice about missing cat pictures shares the bulletin board with a gaming poster."},
        {"LiSInteractionActor_CHChloe_3", {"E4_5A_Corridor_CHChloe_Look01_Triggered"},
            "Chloe stands with her arms folded by the exit, peering through the little square window."},
        {"LiSInteractionActor_CondomPoster_5", {},
            "Beside a framed photograph, a blue poster says \"SAFETY FIRST!\" above a picture of an orange condom."},
        {"LiSInteractionActor_DanielDrawings_21", {},
            "Two drawings hang side by side. Someone has scribbled over the one next to Kate's portrait."},
        {"LiSInteractionActor_Door104Slate_1", {"E4_5A_Corridor_Door104Slate_Look01_Triggered"},
            "Outlined letters beside 104 read \"THE VORTEX CLUB SUCKS ASS — LOVE, EVAN\"."},
        {"LiSInteractionActor_Door105Slate_8", {"E4_5A_Corridor_Door105Slate_Look01_Triggered"},
            "The red-framed board by 105 reads \"SKATEBOARDING IS NOT A CRIME\", one word per line."},
        {"LiSInteractionActor_Door106Slate_2", {"E4_5A_Corridor_Door106Slate_Look01_Triggered"},
            "By 106, \"CAN I HAZ ART?\" sits above a bucktoothed stick figure surrounded by four crude drawings of penises. A tiny face in a tall dark hat is sketched beside it."},
        {"LiSInteractionActor_Door107Slate_18", {"E4_5A_Corridor_Door107Slate_Look01_Triggered"},
            "The green-framed board by 107 says \"BIGFOOTS GOT BIG BALLS\"."},
        {"LiSInteractionActor_Door108Slate_2", {"E4_5A_Corridor_Door108Slate_Look01_Triggered"},
            "A cannabis leaf sits under \"IT’S ALL GOOD IN THE WOODS\" by 108."},
        {"LiSInteractionActor_Door110Slate_0", {"E4_5A_Corridor_Door110Slate_Look01_Triggered"},
            "Two words in small red cursive on the board by 110 read \"sorry kate\"."},
        {"LiSInteractionActor_DormMap_49", {},
            "Names are crossed out on the boys' dorm floor plan. On the wall below it someone has written \"fuck off!\" and \"I FUCKING KNEW YOU WOULD DO THIS\"."},
        {"LiSInteractionActor_GamerGuyzPoster_3", {},
            "A dark poster with three cartoon gamers is pinned to the noticeboard among white and orange flyers."},
        {"LiSInteractionActor_NathanSlate_29", {"E4_5A_Corridor_NathanSlate_Look01_Triggered", "E4_5A_Corridor_NathanSlate_Look02_Triggered"},
            "The board by 111 says \"THE PRESCOTTS RULE THIS TOWN\" in red. \"RULE\" fills a line and is heavily underlined."},
        {"LiSInteractionActor_StopBullyingPoster_7", {},
            "A white flyer headed \"DON’T BE BULLIED\" hangs among the notices opposite room 111."},
        {"LiSInteractionActor_WarrenDoor_2", {},
            "A pink and black poster on Warren's door defaces his portrait. Hot pink scribbles cover his eyes and mouth."},
    },
    E4_5A_NathanRoom_LD = {
        {"LiSInteractionActor_BluRay_8", {"E4_5A_NathanRoom_BluRay_Look01_Triggered"},
            "Rows of movie cases fill the shelves from top to bottom, broken only by three pictures lit in red."},
        {"LiSInteractionActor_BondagePoster_1", {"E4_5A_NathanRoom_BondagePoster_Look01_Triggered"},
            "A black and white poster by the door shows a model with dark straps crossing the back and binding the arms."},
        {"LiSInteractionActor_Book_22", {},
            "A book with a screaming boy on the cover lies by the bed. The title is \"RAGE ON!\""},
        {"LiSInteractionActor_BrokenLamp_1", {"E4_5A_NathanRoom_BrokenLamp_Look01_Triggered"},
            "A split runs down the black shade of the lamp beside Nathan's bed."},
        {"LiSInteractionActor_Camera_4", {"E4_5A_NathanRoom_Camera_Look01_Triggered"},
            "A small black camera rests face up on a green notebook, among loose pens and binders."},
        {"LiSInteractionActor_CouchMarks_2", {},
            "Several parallel scuffs run across the floor from the foot of the couch."},
        {"LiSInteractionActor_Drawer01_18", {},
            "A row of small knobs runs down the wooden chest of drawers beside the bed."},
        {"LiSInteractionActor_ExhibitionPoster_24", {"E4_5A_NathanRoom_ExhibitionPoster_Look01_Triggered"},
            "A woman with swept-back black hair and blue triangular earrings stares out from a lavender poster. \"The New Romantics\" is printed across her orange dress."},
        {"LiSInteractionActor_Lenses_7", {"E4_5A_NathanRoom_Lens_Look01_Triggered"},
            "Several black lenses of different lengths sit on the high shelf above the camera."},
        {"LiSInteractionActor_MaxPhoto_30", {"E4_5A_NathanRoom_MaxPhoto_Look01_Triggered"},
            "A little white-bordered selfie is stuck to the wall by the closet. Max wears a red top."},
        {"LiSInteractionActor_NathanArt01_29", {},
            "Black and white photographs are laid out by the foot of the bed."},
        {"LiSInteractionActor_Pills_5", {"E4_5A_NathanRoom_Pills_Look01_Triggered"},
            "Small green capsules spill from an open prescription bottle beside two boxes and a blue cooler."},
        {"LiSInteractionActor_PornMagazine_31", {},
            "A glossy magazine sticks out from under the bed beside a roll of paper."},
        {"LiSInteractionActor_StuffAboutFather01_6", {},
            "A certificate with an ornate border and gold seal hangs near the door. Beside it, a distorted pink face stares out from a poster reading “MOMMY\nI LOVE U”."},
        {"LiSInteractionActor_StuffAboutFather02_3", {},
            "A small white booklet lies below the shelves of movies."},
        {"LiSInteractionActor_StuffAboutFather03_2", {},
            "A framed photo of a man and a small boy sits on the desk beside the monitor."},
        {"LiSInteractionActor_StuffFromAltar_31", {"E4_5A_NathanRoom_StuffFromAltar_Look01_Triggered"},
            "A photograph from Kate's memorial sits among Nathan's things in the closet."},
        {"LiSInteractionActor_ThreePosters_20", {"E4_5A_NathanRoom_ThreePosters_Look01_Triggered"},
            "Red lights shine on three black and white prints among the movies. Pale, distorted human figures hunch and twist against black backgrounds."},
    },
    E4_4A_Beach_LD = {
        {"LiSInteractionActor_DeflatedBeachball_0", {"E4_4A_Beach_DeflatedBeachball_Look01_Triggered"},
            "A pink, green and yellow beach ball lies flat among sticks beside a sign reading \"HELP KEEP THE BEACH CLEAN. USE THE TRASH CAN.\""},
        {"LiSInteractionActor_DogPlate_4", {"E4_4A_Beach_DogPlate_Look01_Triggered"},
            "A round metal bowl is full to the brim with brown chunks of food. A few have spilled onto the pavement."},
        {"LiSInteractionActor_EmptyBottles_8", {"E4_4A_Beach_EmptyBottles_Look01_Triggered"},
            "Empty brown bottles lie scattered in the sand among twigs and fallen leaves behind the RV."},
        {"LiSInteractionActor_Garbage_18", {"E4_4A_Beach_Garbage_Look01_Triggered"},
            "Bulging black garbage bags tied with yellow drawstrings sit by the rocks behind the folding table."},
        -- The actor is named NoCampingSign. The readable face at this spot prohibits parking.
        {"LiSInteractionActor_NoCampingSign_12", {"E4_4A_Beach_NoCampingSign_Look01_Triggered"},
            "A white sign on the chain reads \"NO PARKING ON THE BEACH\" in red letters."},
        {"LiSInteractionActor_PanEstatesFlyer_1", {},
            "A crumpled blue flyer is stuck to the side of the dumpster near the path."},
        {"LiSInteractionActor_Path_1", {"E4_4A_Beach_Path_Look01_Triggered"},
            "A wooden arrow points right. \"HIKING TRAIL TO THE LIGHTHOUSE\", about 15 minutes. A blue stripe marks \"EASY TRAIL\", a red one \"HARD TRAIL\". Below, \"NO CAMPING. DO NOT FEED THE ANIMALS\"."},
        {"LiSInteractionActor_RVDoor_3", {},
            "A narrow door with a louvered panel opens onto a little metal step under the awning."},
        {"LiSInteractionActor_RVWindow02_1", {"E4_4A_Beach_RVWindow02_Look01_Triggered"},
            "This long rectangular window under the awning is so cloudy that nothing inside is visible."},
        {"LiSInteractionActor_TableAndChair_2", {"E4_4A_Beach_TableAndChair_Look01_Triggered"},
            "A bright red floral folding chair with a yellow frame faces a scuffed blue camping table."},
        {"LiSInteractionActor_Whales_0", {"E4_4A_Beach_Whales_Look01_Triggered"},
            "Dead whales lie scattered along the shore. Their huge gray bodies dwarf the striped barriers around them.",
            {"LiSInteractionActor_Whales_1", "LiSInteractionActor_Whales_2"}, {
                LiSInteractionActor_Whales_0 = "Beyond the tape, a whale lies near the surf with its deeply ridged throat facing inland.",
                LiSInteractionActor_Whales_1 = "A huge gray whale lies below the rocks, its head almost touching the black and yellow tape. More bodies stretch away along the beach.",
                LiSInteractionActor_Whales_2 = "Gulls gather by a whale on the sand. Its broad, pale side catches the sunlight.",
            }},
    },
    E4_3C_ChloeRoom_LD = {
        {"LiSInteractionActor_Computer_1", {"E4_3C_ChloeRoom_Computer_Look01_Triggered"},
            "An open laptop faces the chair under the window. A printer, plates and bottles crowd the desk."},
        -- Investigate switches to the board reader. The seven group descriptions here are for Home outside that view.
        {"LiSInteractionActor_DarkRoom_0", {},
            "On the smaller corkboard, strips of phone messages hang above highlighted ledger entries. Two rows of black and white photographs with yellow notes fill the bottom."},
        {"LiSInteractionActor_David_0", {},
            "A photo of a red pickup's tailgate tops a stack of license plate pictures."},
        {"LiSInteractionActor_David_1", {},
            "Red marks dot a plan of Blackwell Academy taped to the board."},
        {"LiSInteractionActor_David_10", {},
            "A rear view of a red pickup shows strips of tape over one taillight."},
        {"LiSInteractionActor_David_11", {},
            "The upper left tracking log has closely spaced rows of figures. In close-up, T W N P K S is highlighted."},
        {"LiSInteractionActor_David_12", {},
            "A table fills the top part of the upper right sheet. In close-up, a yellow stripe highlights T P F T H L K."},
        {"LiSInteractionActor_David_13", {},
            "Narrow upright taillights flank the trunk of a gray sedan."},
        {"LiSInteractionActor_David_15", {},
            "A photo catches Nathan crouched over Warren beside a vehicle, his fist drawn back."},
        {"LiSInteractionActor_David_16", {},
            "An angled view of a red truck shows an unbroken left taillight and a silver bumper."},
        {"LiSInteractionActor_David_17", {},
            "Small stickers dot the back of Chloe's truck above a partly obscured plate."},
        {"LiSInteractionActor_David_18", {},
            "Columns of coordinates fill the lower left sheet. In close-up, T W L G H T Z N is highlighted."},
        {"LiSInteractionActor_David_19", {},
            "The red truck is photographed from the driver's side. Nathan is visible at the wheel."},
        {"LiSInteractionActor_David_2", {},
            "A shot of Nathan and Warren on the ground tops a small stack of color photographs."},
        {"LiSInteractionActor_David_20", {},
            "The lower right printout groups the coordinates in rows of varying height. In close-up, S X F T N D R is highlighted."},
        {"LiSInteractionActor_David_3", {},
            "A short typed note about Rachel fits on a narrow, ragged scrap."},
        {"LiSInteractionActor_David_34", {},
            "A jumble of scrap fills a photograph of the junkyard. A yellow note covers one corner."},
        {"LiSInteractionActor_David_35", {},
            "Two yellow notes hang beside a photograph of Blackwell Academy behind trees."},
        {"LiSInteractionActor_David_36", {},
            "A row of cars faces the water in a picture of the beach parking lot."},
        {"LiSInteractionActor_David_37", {},
            "A large house stands among pines. Two yellow notes overlap the bottom of the photograph."},
        {"LiSInteractionActor_David_38", {},
            "A photograph shows a barn partly hidden by trees. A single yellow note covers the top left corner."},
        {"LiSInteractionActor_David_39", {},
            "Two notes overlap the photograph of a whale above the words Two Whales Diner."},
        {"LiSInteractionActor_David_4", {},
            "A close-up of Max outside a brick building heads a stack of photographs."},
        {"LiSInteractionActor_David_40", {},
            "A tall price sign casts a long shadow across a gas station forecourt by the water."},
        {"LiSInteractionActor_David_41", {},
            "A photograph of a dense stand of pines has a yellow note at the bottom."},
        {"LiSInteractionActor_David_5", {},
            "A black and white shot of Rachel and Frank by the RV sits above a printed report."},
        {"LiSInteractionActor_David_6", {},
            "A red pin holds several pages of tracking records together."},
        {"LiSInteractionActor_David_7", {},
            "Two black and white pictures of Kate run across the top of a report."},
        {"LiSInteractionActor_David_8", {},
            "Nathan and a blond student stand face to face by a wall. The photograph is taken from a distance."},
        {"LiSInteractionActor_David_9", {},
            "Kate looks sideways with one hand at her lips in the top photograph."},
        {"LiSInteractionActor_DavidBoard_14", {},
            "In the middle of the big board, a campus plan, reports, columns of figures and stacks of surveillance photos are pinned in two rows."},
        {"LiSInteractionActor_DavidStep2_9", {},
            "Four sheets of coordinates form a square beside seven color photographs, including several similar red trucks."},
        {"LiSInteractionActor_DeadBlueBird_0", {"E4_3C_ChloeRoom_DeadBlueBird_Look01_Triggered"},
            "A little blue bird lies dead on the floor among boots and empty soda cans."},
        {"LiSInteractionActor_Frank_0", {},
            "A long, narrow sheet pairs names with dog breeds in two handwritten columns."},
        {"LiSInteractionActor_Frank_1", {},
            "The upper left ledger page covers the end of September and the start of October."},
        {"LiSInteractionActor_Frank_19", {},
            "A yellow stripe marks an October 4 entry for Blackwell on a torn strip of ledger paper."},
        {"LiSInteractionActor_Frank_2", {},
            "The bottom center ledger page has seven entries for October 5 and three for October 6, all in black."},
        {"LiSInteractionActor_Frank_20", {},
            "A short piece of ledger paper highlights an early morning entry for October 7."},
        {"LiSInteractionActor_Frank_21", {},
            "A highlighted ledger entry lists Blackwell in the afternoon on October 7."},
        {"LiSInteractionActor_Frank_22", {},
            "A narrow slip of paper bears a typed note about an accusation against Rachel."},
        {"LiSInteractionActor_Frank_23", {},
            "Thick blue handwriting covers a repair estimate. The note is addressed to Frank."},
        {"LiSInteractionActor_Frank_24", {},
            "A long, narrow sheet pairs names with dog breeds in two handwritten columns."},
        {"LiSInteractionActor_Frank_25", {},
            "Lines of handwriting nearly fill a letter signed with a heart and Rachel's initials."},
        {"LiSInteractionActor_Frank_26", {},
            "A glossy photograph shows Frank holding Rachel from behind."},
        {"LiSInteractionActor_Frank_27", {},
            "Rachel sits in the driver's seat with her hands on the wheel. Small pictures line the windshield pillar."},
        {"LiSInteractionActor_Frank_28", {},
            "A wide strip of tape holds a battered brown account book to the board."},
        {"LiSInteractionActor_Frank_29", {},
            "On the upper right ledger page, entries for October 2 and 3 appear in two colors of ink."},
        {"LiSInteractionActor_Frank_3", {},
            "The top center ledger page covers October 1 and the morning of October 2."},
        {"LiSInteractionActor_Frank_31", {},
            "A strip of ledger paper highlights a late night October 7 entry for the beach."},
        {"LiSInteractionActor_Frank_33", {},
            "Yellow highlighting runs across a September 30 entry torn from the ledger."},
        {"LiSInteractionActor_Frank_4", {},
            "The bottom right ledger page lists October 7 transactions in a ruled grid."},
        {"LiSInteractionActor_Frank_5", {},
            "The lower left ledger page covers October 3 and 4. One name appears twice on the fourth."},
        {"LiSInteractionActor_Frank_6", {},
            "A torn ledger entry for late on October 4 is marked in yellow."},
        {"LiSInteractionActor_FrankBoard_0", {},
            "At the top of the big board, a strip of tape holds a brown book beside a group of letters, lists and photographs of Rachel."},
        {"LiSInteractionActor_FrankStep2_8", {},
            "Six pages ruled in red form two rows of three. A narrow, handwritten list of names hangs to the left."},
        {"LiSInteractionActor_Gun_1", {"E4_3C_ChloeRoom_Gun_Look01_Triggered", "E4_3C_ChloeRoom_Gun_Look02_Triggered", "E4_3C_ChloeRoom_Gun_Look03_Triggered"},
            "A dark gun rests on a magazine on the smaller box beside Chloe's bed."},
        {"LiSInteractionActor_Nathan_0", {},
            "Nathan's portrait is clipped to the upper left of a Blackwell student record."},
        {"LiSInteractionActor_Nathan_1", {},
            "Several sets of numbers are scrawled in blue and red on a torn scrap."},
        {"LiSInteractionActor_Nathan_10", {},
            "Two clusters of messages on the rightmost printout span the night of September 30 into October 1."},
        {"LiSInteractionActor_Nathan_11", {},
            "Six message bubbles alternate across the October 4 printout about a late delivery."},
        {"LiSInteractionActor_Nathan_12", {},
            "The leftmost printout shows an early morning conversation on October 7."},
        {"LiSInteractionActor_Nathan_2", {},
            "Three message bubbles fill a short strip printed from Nathan's phone on the afternoon of October 4."},
        {"LiSInteractionActor_Nathan_21", {},
            "Strips of tape hold a black smartphone to the board, screen facing out."},
        {"LiSInteractionActor_Nathan_22", {},
            "Nathan's portrait is clipped to the upper left of a Blackwell student record."},
        {"LiSInteractionActor_Nathan_23", {},
            "Several sets of numbers are scrawled in blue and red on a torn scrap."},
        {"LiSInteractionActor_Nathan_24", {},
            "A small red, white and blue prepaid card has a rectangular hole where the SIM was."},
        {"LiSInteractionActor_Nathan_3", {},
            "A pale figure with a spiral on its chest sprawls across a dark Vortex Club party flyer."},
        {"LiSInteractionActor_Nathan_4", {},
            "A small red, white and blue prepaid card has a rectangular hole where the SIM was."},
        {"LiSInteractionActor_Nathan_5", {},
            "Strips of tape hold a black smartphone to the board, screen facing out."},
        {"LiSInteractionActor_Nathan_6", {},
            "Eyes and a distorted face emerge from a cluster of dark marks on white paper."},
        {"LiSInteractionActor_Nathan_7", {},
            "A large letter B in a square marks the top of a disciplinary letter."},
        {"LiSInteractionActor_Nathan_8", {},
            "A pale figure with a spiral on its chest sprawls across a dark Vortex Club party flyer."},
        {"LiSInteractionActor_Nathan_9", {},
            "The upper left printout shows four late-night texts from October 7."},
        {"LiSInteractionActor_NathanBoard_15", {},
            "At the bottom of the big board, Nathan's phone and a small card hang beside his student file, a party flyer and loose papers."},
        -- Two older placement targets have no selected-clue metadata. Neither is a cursor item.
        {"LiSInteractionActor_Nathanclue_0", {},
            "This scrap belongs to the group of papers about Nathan beside the phone."},
        {"LiSInteractionActor_NathanNote_0", {},
            "A small note belongs to Nathan's group of clues at the bottom of the board."},
    },
    E4_6A_OldFarm_LD = {
        {"LiSInteractionActor_1stFloor_3", {"E4_6A_OldFarm_1stFloor_Look01_Triggered"},
            "A platform of rough planks projects from the wall above a stack of bales and crates."},
        {"LiSInteractionActor_2ndFloor_1", {},
            "The edge of the hayloft is a second high wooden ledge above the small platform."},
        {"LiSInteractionActor_BarnDoor_0", {},
            "A loose sheet of corrugated metal rests against the side of the barn, beside upright planks and bales of hay."},
        {"LiSInteractionActor_BarnEntrance2_1", {},
            "Missing boards leave a gap just wide enough to slip sideways into the barn."},
        {"LiSInteractionActor_BarnEntrance_0", {},
            "Daylight shows through a narrow gap in the planks next to the shelves."},
        {"LiSInteractionActor_CHChloe_7", {"E4_6A_OldFarm_CHChloe_Look01_Triggered"},
            "Chloe leans in close to the barn's tall double doors, her face turned to the crack between them."},
        -- Search opens a picture. The picture reader describes what Max takes out.
        {"LiSInteractionActor_Crate01_0", {},
            "A cardboard box sits on a high shelf beside other small boxes."},
        {"LiSInteractionActor_Crate02_2", {},
            "A low wooden chest near the double doors holds a jumble of old files and loose papers."},
        {"LiSInteractionActor_ElectricBox_7", {"E4_6A_OldFarm_ElectricBox_Look01_Triggered"},
            "Thick black power lines run from a pole to a small box high on the barn wall."},
        {"LiSInteractionActor_Hatch01_33", {},
            "Loose straw covers a broad, flat patch of floor under the wall shelf."},
        {"LiSInteractionActor_Hatch02_32", {},
            "A large rectangular metal hatch lies flush with the barn floor. The padlock has come away."},
        {"LiSInteractionActor_Haystack02_31", {"E4_6A_OldFarm_Haystack02_Interact01_Triggered", "E4_6A_OldFarm_Haystack02_Look01_Triggered"},
            "Rectangular bales of straw are stacked at uneven heights beneath the wooden platform."},
        {"LiSInteractionActor_Hook01_3", {"E4_6A_OldFarm_Hook01_Look01_Triggered", "E4_6A_OldFarm_Hook01_Look02_Triggered"},
            "A rusty hook at the end of a thick rope hangs against a wooden post. The rope runs up to a pulley in the rafters."},
        {"LiSInteractionActor_Hook01B_4", {"E4_6A_OldFarm_Hook01B_Look01_Triggered"},
            "From the loft, the rope runs down to a hook on the post beside the hatch."},
        {"LiSInteractionActor_Hook02_4", {"E4_6A_OldFarm_Hook02_Look01_Triggered"},
            "A length of heavy rope hangs from a pulley by the open edge of the loft."},
        {"LiSInteractionActor_NoTrespassingSign_8", {"E4_6A_OldFarm_NoTrespassingSign_Look01_Triggered"},
            "White paint on a dark board along the fence spells \"NO TRESPASSING\"."},
        {"LiSInteractionActor_OldCar_0", {"E4_6A_OldFarm_OldCar_Look01_Triggered"},
            "Rust covers an old rounded car in the long grass. The hood sits crooked above a chrome grille and round headlights."},
        {"LiSInteractionActor_OldFork_36", {"E4_6A_OldFarm_OldFork_Look01_Triggered", "E4_6A_OldFarm_OldFork_Look02_Triggered"},
            "A long-handled pitchfork leans against the cross-braced planks at the far end of the barn."},
        {"LiSInteractionActor_OldPliers_0", {"E4_6A_OldFarm_OldPliers_Look02_Triggered"},
            "A pair of rusted pliers lies among metal boxes and an old lock by the side wall."},
        {"LiSInteractionActor_OldTractor_13", {"E4_6A_OldFarm_OldTractor_Look01_Triggered"},
            "Faded orange paint covers the tractor's long hood and square grille. Its back tires tower over the small front wheels."},
        {"LiSInteractionActor_OldWoodenChest_11", {"E4_6A_OldFarm_OldWoodenChest_Look01_Triggered"},
            "The lid of a large wooden chest stands open against the wall. Papers and a book lie inside."},
        {"LiSInteractionActor_Owl_1", {"E4_6A_OldFarm_Owl_Look01_Triggered"},
            "A mottled brown owl perches on a wooden tool handle lying across a bale of hay in the loft. Pale rings around its eyes stand out under pointed ear tufts."},
        {"LiSInteractionActor_PhotoFarm_5", {},
            "A creased photograph of a barn rests on a barrel by the double doors."},
        {"LiSInteractionActor_PhotoPortrait_6", {},
            "A small, faded portrait of a man hangs among the photographs on the plank wall."},
        {"LiSInteractionActor_PicklockReinforcedDoor_5", {"E4_6A_OldFarm_PicklockReinforcedDoor_Look01_Triggered"},
            "Three rows of numbers sit above A, zero and B. The 2, 4 and 5 keys are visibly more worn than the others."},
        {"LiSInteractionActor_RustyButton_6", {"E4_6A_OldFarm_RustyButton_Look01_Triggered"},
            "A rusty control box is fixed to a wooden post. A red button sits above a green one."},
        {"LiSInteractionActor_RustyPlank01_19", {},
            "Straw lies in a patch near a support post at the back corner of the barn."},
        {"LiSInteractionActor_RustyPlank02_0", {},
            "Loose hay covers the floor between the stacked bales near the middle of the barn."},
        {"LiSInteractionActor_RustyPlank03_3", {},
            "A patch of flattened straw borders the bales beside the central aisle."},
        {"LiSInteractionActor_TireTracks2_7", {"E4_6A_OldFarm_TireTracks2_Look01_Triggered"},
            "Two tracks continue under the barn doors, cutting across the dusty floor inside."},
        {"LiSInteractionActor_TireTracks_5", {"E4_6A_OldFarm_TireTracks_Look01_Triggered"},
            "Two wide tire tracks press deep tread marks into the dirt right up to the closed barn doors."},
        {"LiSInteractionActor_TrapLock_1", {"E4_6A_OldFarm_TrapLock_Look01_Triggered"},
            "The torn-off padlock dangles above the floor on the end of the rope."},
        {"LiSInteractionActor_WoodenPlank_22", {},
            "The end of a loose board sticks out of the straw near the back wall."},
    },
    E4_6A_DarkRoom_LD = {
        {"LiSInteractionActor_Alcohol_40", {"E4_6A_DarkRoom_Alcohol_Look01_Triggered"},
            "An amber bottle stands on the low table between a newspaper pile and a music dock."},
        {"LiSInteractionActor_Cans_10", {"E4_6A_DarkRoom_Cans_Look01_Triggered"},
            "White cans stacked on the top shelf have blue labels reading \"MUSHROOMS\"."},
        {"LiSInteractionActor_Computer_29", {},
            "A large monitor and keyboard occupy the end of a blue glass desk."},
        {"LiSInteractionActor_ConstructionPapers_22", {},
            "A white document lies on a gray drawer unit beside the glowing light table."},
        {"LiSInteractionActor_CupBoard02_50", {},
            "A recessed handle is set into another sliding cupboard door, closer to the computer."},
        {"LiSInteractionActor_DrugBottles_46", {"E4_6A_DarkRoom_DrugBottles_Look01_Triggered", "E4_6A_DarkRoom_DrugBottles_Look02_Triggered"},
            "Two small glass vials with metal caps and white labels stand upright in a shallow steel tray on the cart."},
        {"LiSInteractionActor_DuctTape_49", {"E4_6A_DarkRoom_DuctTape_Look01_Triggered"},
            "A thick roll of dark gray tape sits between a water bottle and a paper towel roll next to the sink."},
        {"LiSInteractionActor_Food_8", {"E4_6A_DarkRoom_Food_Look01_Triggered"},
            "On a metal shelf, yellow boxes marked “cereals” lie beside red cartons. A cartoon boy holds a spoon over a bowl."},
        {"LiSInteractionActor_InstructionNote_28", {},
            "A small handwritten note is stuck to the edge of the computer monitor."},
        {"LiSInteractionActor_KateFile_54", {},
            "A red binder labeled \"KATE\" sits on top of \"VICTORIA\" beside the keyboard. In Kate's file, white handwriting surrounds two black-and-white photos on black pages." .. binder_labels},
        -- The jacket is visible, but its streamed interaction has no enabled actions.
        {"LiSInteractionActor_NathanJacket", {},
            "A red letterman jacket with striped cuffs hangs over the plastic covering the sofa."},
        {"LiSInteractionActor_NewspapersPile_34", {},
            "The Arcadia Bay Beacon tops a stack of folded newspapers on the low table in front of the couch."},
        {"LiSInteractionActor_PhotoCrate_37", {"E4_6A_DarkRoom_PhotoCrate_Look01_Triggered"},
            "A folded tripod leans against two stacked black equipment cases. A long lens stands beside the top case."},
        {"LiSInteractionActor_PhotoPrinter_33", {"E4_6A_DarkRoom_PhotoPrinter_Look01_Triggered"},
            "Above the wide printer, a black-and-white photo shows a seated, long-haired figure, arms pulled back. Dark bands cross the upper arms and thighs."},
        {"LiSInteractionActor_Picture02_14", {"E4_6A_DarkRoom_Picture02_Look01_Triggered"},
            "In a framed black and white image, a pair of hands covers a face. Two wide eyes peer between the spread fingers."},
        {"LiSInteractionActor_Picture03_16", {"E4_6A_DarkRoom_Picture03_Look01_Triggered"},
            "A signed illustration shows a girl pulling a mass of pink, wormlike creatures from her mouth. More protrude from her eye and nose."},
        {"LiSInteractionActor_PsychiatristLetter_43", {},
            "A printed letter lies beside an amber pill bottle on the counter by the sink. Two more bottles stand in a tray behind it."},
        {"LiSInteractionActor_RachelFile_52", {},
            "The red binder labeled \"RACHEL\" lies open on the glass desk. Across the rings, two photos face a single larger print." .. binder_labels},
        {"LiSInteractionActor_ReinforcedDoor_2", {"E4_6A_DarkRoom_ReinforcedDoor_Look01_Triggered"},
            "A wheel and a long upright handle protrude from a thick steel door at the end of the passage."},
        {"LiSInteractionActor_SealedNeedles_48", {"E4_6A_DarkRoom_SealedNeedles_Look01_Triggered"},
            "Individually wrapped syringes lie side by side in the steel tray beside two small bottles."},
        {"LiSInteractionActor_SeanLetter_53", {},
            "A letter lies flat on the blue desktop in front of the monitor."},
        {"LiSInteractionActor_Tripod_36", {"E4_6A_DarkRoom_Tripod_Look01_Triggered"},
            "A camera stands on a silver three-legged tripod trained on the white backdrop. Black cables trail across the floor."},
        {"LiSInteractionActor_Water_6", {"E4_6A_DarkRoom_Water_Look01_Triggered"},
            "Tall blue bottles line the shelf below the food. The dark labels read “Water” over snowcapped peaks."},
    },
    E4_8B_Cloakroom_LD = {
        {"LiSInteractionActor_CHStella_1", {},
            "Stella stands behind the coat check table in glasses and a blue sweatshirt with a yellow hood. A green clip holds back her hair."},
    },
    E4_8B_MenToilets_LD = {
        {"LiSInteractionActor_Bra_0", {"E4_8B_MenToilets_Bra_Look01_Triggered"},
            "A purple bra hangs over the top of a blue stall partition, one strap dangling."},
        {"LiSInteractionActor_CHJustin_37", {"E4_8B_MenToilets_CHJustin_Look01_Triggered"},
            "Justin, in a red cap, glasses and a dark hoodie, has a cup by the sinks."},
        {"LiSInteractionActor_ClosedDoor_49", {"E4_8B_MenToilets_ClosedDoor_Look01_Triggered"},
            "A blond student knocks on the closed blue stall door. Behind her, a heart stands for love in \"I ♥ WARREN GRAHAM\"."},
        {"LiSInteractionActor_DrunkGuy_50", {"E4_8B_MenToilets_DrunkGuy_Look01_Triggered"},
            "A student in a green jacket kneels with his head over the toilet. Above him someone has written \"MAX IS A FEMINAZI\"."},
        {"LiSInteractionActor_Graffiti01_41", {"E4_8B_MenToilets_Graffiti01_Look01_Triggered"},
            "Black lettering on the partition reads \"KILL THE PRESCOTTS\". Above the urinals, the outline of a penis encloses \"Victoria loves The D\"."},
        {"LiSInteractionActor_Graffiti03_45", {"E4_8B_MenToilets_Graffiti03_Look01_Triggered"},
            "Between two metal panels, a cartoon Max stands with hands on hips, wearing a cape, boots and an M on her chest. Below it, \"SUPER-MAX LIVES!\""},
        {"LiSInteractionActor_Graffiti04_46", {"E4_8B_MenToilets_Graffiti04_Look01_Triggered"},
            "Red cursive on the tiles by the sinks reads \"exit the vortex club!!!\""},
        {"LiSInteractionActor_GraffitiCollectible_1", {},
            "A skeleton drawn on the low divider stops at the ribs. From the doorway, Justin's head lines up with it."},
        {"LiSInteractionActor_PartyPoster02_30", {"E4_8B_MenToilets_PartyPoster02_Look01_Triggered"},
            "Above a slumped student, meteors streak toward a burning Earth. \"10-10-13 Thursday night. End of the World Party. Blackwell Swimming Pool. Vortex Club.\""},
        {"LiSInteractionActor_ToiletPaper_16", {"E4_8B_MenToilets_ToiletPaper_Look01_Triggered"},
            "White toilet paper trails among discarded cups and cans. On the tiled divider, a face beside the words \"Dana needs a Baby Daddy\"."},
    },
    E4_8B_Pool_LD = {
        {"LiSInteractionActor_BigfootGraffiti_12", {"E4_8B_Pool_BigfootGraffiti_Look01_Triggered"},
            "A crude sketch on the wall shows Bigfoot mounting an otter."},
        {"LiSInteractionActor_Bouncer_5", {"E4_8B_Pool_Bouncer_Look01_Triggered"},
            "A tall student with dark hair and white bands on his sleeves guards the VIP curtain, arms folded."},
        {"LiSInteractionActor_CHCourtney_2", {
            "E4_8B_Pool_CHCourtney_Look01_Triggered",
            "E4_8B_Pool_CHCourtney_Look02_Triggered",
            "E4_8B_Pool_CHCourtney_Look03_Triggered",
            "E4_8B_Pool_CHCourtney_Look04_Triggered",
        },
            "Courtney, in a black and white striped top and heels, leans on the drinks counter beside stacks of cups."},
        {"LiSInteractionActor_CHDaniel_34", {"E4_8B_Pool_CHDaniel_Look01_Triggered"},
            "Daniel wears glasses and an open hoodie over a black graphic T-shirt. He faces Brooke at the drinks table."},
        {"LiSInteractionActor_CHLuke_33", {"E4_8B_Pool_CHLuke_Look01_Triggered"},
            "Luke sits hunched forward on a bench, a drink in one hand and a dark cap pulled low over his eyes."},
        {"LiSInteractionActor_LightStick_13", {"E4_8B_Pool_LightStick_Look01_Triggered"},
            "A bundle of glow sticks fans out of a dark tin on the table with the guest list."},
        {"LiSInteractionActor_NoRunningNoDivingSign_19", {"E4_8B_Pool_NoRunningNoDivingSign_Look01_Triggered"},
            "Below \"NO RUNNING, NO DIVING\", someone has added \"NO FUCKING\" in heavily underlined letters."},
        {"LiSInteractionActor_PilesOfBottles_8", {"E4_8B_Pool_PilesOfBottles_Look01_Triggered"},
            "Rows of tall cans with lightning bolts on the sides stand beside two large bottles of soda."},
        {"LiSInteractionActor_RejectedMember_10", {"E4_8B_Pool_RejectedMember_Look01_Triggered"},
            "A student in a dark hoodie gestures at the bouncer, who keeps his arms crossed."},
        {"LiSInteractionActor_TwoMoons_2", {},
            "Two full moons shine through the high windows above the Otters logo. One hangs a little higher than the other."},
        {"LiSInteractionActor_VIPKeeper_4", {"E4_8B_Pool_VIPKeeper_Look01_Triggered"},
            "A strawberry blond girl in a teal cardigan sits at the VIP table. A blue-lined guest list lies on a clipboard in front of her."},
        {"LiSInteractionActor_VortexClubLogo_3", {"E4_8B_Pool_VortexClubLogo_Look01_Triggered"},
            "The black banner reads \"VORTEX CLUB. VIP ONLY\" in white, with a square face in sunglasses between the last two words."},
    },
    E4_8B_VIP_LD = {
        {"LiSInteractionActor_AlcoholBottles_1", {"E4_8B_VIP_AlcoholBottles_Look01_Triggered"},
            "Empty liquor bottles stand in a tight cluster on the floor by the VIP seats."},
        {"LiSInteractionActor_Barman_59", {"E4_8B_VIP_Barman_Look01_Triggered"},
            "A student in a dark knit cap shakes a cocktail behind a bar lined with cans, cups and liquor bottles."},
        {"LiSInteractionActor_CHChloe_1", {"E4_8B_VIP_CHChloe_Look01_Triggered"},
            "Chloe stands with folded arms by the door beside the life ring. Bright blue hair sticks out from under her beanie."},
        {"LiSInteractionActor_CHDana_68", {"E4_8B_VIP_CHDana_Look01_Triggered"},
            "Dana dances with Trevor. Her hair is in a high ponytail and her bracelets glow as she raises her arms."},
        {"LiSInteractionActor_CHHayden_73", {"E4_8B_VIP_CHHayden_Look01_Triggered"},
            "Hayden sprawls between two girls on the white sofa, arms stretched along the back. His shirt reads \"NORTH SIDE\". Above him, two party posters and a \"LIFEGUARD\" sign."},
        {"LiSInteractionActor_Chipsz_9", {"E4_8B_VIP_Chips_Look01_Triggered"},
            "Tall snack tubes stand beside rows of red cups on the VIP bar. One tube lies on its side."},
        {"LiSInteractionActor_CHJuliet_70", {"E4_8B_VIP_CHJuliet_Look01_Triggered"},
            "Juliet leans in close to Zachary on a white sofa, one arm around his shoulders."},
        {"LiSInteractionActor_CHLogan_64", {"E4_8B_VIP_CHLogan_Look01_Triggered", "E4_8B_VIP_CHLogan_Look02_Triggered"},
            "Logan stands near Victoria in a red letterman jacket with a large B on the chest."},
        {"LiSInteractionActor_CHTaylor_66", {"E4_8B_VIP_CHTaylor_Look01_Triggered"},
            "Taylor stands near the curtain in a dark cardigan and layered necklaces. Her long blond hair has straight bangs."},
        {"LiSInteractionActor_CHTrevor_82", {"E4_8B_VIP_CHTrevor_Look01_Triggered"},
            "In a blue hoodie, Trevor bends his knees wide and flings his arms out as he dances with Dana."},
        {"LiSInteractionActor_CHVictoria_72", {
            "E4_8B_VIP_CHVictoria_Look01_Triggered",
            "E4_8B_VIP_CHVictoria_Look02_Triggered",
            "E4_8B_VIP_CHVictoria_Look03_Triggered",
            "E4_8B_VIP_CHVictoria_Look04_Triggered",
        },
            "Victoria's blond hair is swept to one side. White beads gleam below the black collar of her peach blouse."},
        {"LiSInteractionActor_CHZachary_75", {"E4_8B_VIP_CHZachary_Look01_Triggered"},
            "Zachary, in a striped hoodie, kisses Juliet on the white sofa, one hand on her knee."},
        {"LiSInteractionActor_door_1", {},
            "A door with a small, dark window stands between a life ring and the oxygen kit."},
        {"LiSInteractionActor_DrunkGirl_57", {"E4_8B_VIP_DrunkGirl_Look01_Triggered"},
            "A girl lies curled on her side on a white sofa. One arm hangs over the edge."},
        {"LiSInteractionActor_Graffiti01_6", {"E4_8B_VIP_Graffiti01_Look01_Triggered"},
            "Large blue script above the seats reads \"fuck your selfie\"."},
        {"LiSInteractionActor_Graffiti02_81", {"E4_8B_VIP_Graffiti02_Look01_Triggered"},
            "Scrawled in red on the wall, \"KATE MARSH RIP\"."},
        {"LiSInteractionActor_OxygenKit_2", {"E4_8B_VIP_OxygenKit_Look01_Triggered"},
            "Yellow straps cross a red emergency bag marked \"OXYGEN\" in white."},
        {"LiSInteractionActor_Pipe_1", {"E4_8B_VIP_Pipe_Look01_Triggered"},
            "A tall glass water pipe stands on the floor beside a couch."},
        {"LiSInteractionActor_Zen_7", {},
            "An empty black chair with a mesh back faces the party, beside a low table with a small lamp."},
    },
    E4_8B_SwimPool_LD = {
        {"LiSInteractionActor_DJ_83", {"E4_8B_SwimPool_DJ_Look01_Triggered"},
            "In a cap and a black shirt marked \"FATE\", DJ Doom stands at a mixing console high above the crowd, under an enormous spiral."},
        {"LiSInteractionActor_EntranceCurtain_0", {},
            "A heavy curtain screens the pool from the coat check."},
        {"LiSInteractionActor_LineDrum_1", {"E4_8B_SwimPool_LineDrum_Look01_Triggered"},
            "A thick line of blue and yellow lane floats is wound around a huge reel, blocking a narrow path along the deck."},
        {"LiSInteractionActor_MenToiletsDoor_1", {},
            "On the pool side, a handwritten \"RESTROOM\" sign is taped over a red party poster. On the other side the door has a dark rectangular window."},
        {"LiSInteractionActor_VIPBackCurtain_0", {},
            "A narrow opening in the curtains leads behind the stacks of sound equipment at the DJ booth."},
        {"LiSInteractionActor_VIPFrontCurtain_4", {},
            "A floor-length gray curtain hangs behind the bouncer and the table with the VIP list."},
    },
}

-- Only a newly triggered action describes its outcome. Home checks the
-- current state again, including after a rewind.
function M.register(register)
    register("E4_2B_Garage_LD", "LiSInteractionActor_Window_21", {
        facts = {"E4_2B_Garage_Window_Look01_Triggered", "E4_2B_Garage_Window_Look02_Triggered"},
        description = function(_, trigger, room)
            if trigger == "E4_2B_Garage_Window_Look02_Triggered" or room == "E4_2B_Garden_LD" then
                return "Through the half-raised blind, Chloe lies under a red blanket, surrounded by medical equipment."
            end
            return "A faded drawing leans against the picket fence. Beyond it, white railings stand out against a red house."
        end,
    })
    register("E4_2D_Garage_LD", "LiSInteractionActor_E4Drawer01_2", {
        facts = {"E4_2D_Garage_E4Drawer01_Interact01_Triggered", "E4_2D_Garage_E4Drawer01_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger then return "A box with a white cross and other medical supplies fill the drawer." end
            return "The left drawer sits under the blue tissue box."
        end,
    })
    register("E4_2D_Garage_LD", "LiSInteractionActor_E4Drawer02_3", {
        facts = {"E4_2D_Garage_E4Drawer02_Interact01_Triggered", "E4_2D_Garage_E4Drawer02_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger then return "A bottle of lotion stands among small white boxes." end
            return "The right drawer is below the bottles on Chloe's bedside chest."
        end,
    })
    register("E4_2D_Garage_LD", "LiSInteractionActor_E4Drawer03_4", {
        facts = {"E4_2D_Garage_E4Drawer03_Interact01_Triggered", "E4_2D_Garage_E4Drawer03_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger == "E4_2D_Garage_E4Drawer03_Interact01_Triggered" then
                return "Max pulls the DVD from a row of colorful cases."
            end
            if trigger == "E4_2D_Garage_E4Drawer03_Interact02_Triggered" then
                return "Rows of disc cases stand on edge inside the drawer."
            end
            return "The left drawer of the black cabinet sits beneath the snow globes."
        end,
    })
    register("E4_2B_Garage_LD", "LiSInteractionActor_E4Drawer01_2", {
        facts = {"E4_2B_Garage_E4Drawer01_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger then return "A box with a white cross and other medical supplies fill the drawer." end
            return "A small drawer sits beneath the tissues, within reach of the bed."
        end,
    })
    register("E4_2B_Garage_LD", "LiSInteractionActor_E4Drawer02_3", {
        facts = {"E4_2B_Garage_E4Drawer02_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger then return "A bottle of lotion stands among small white boxes." end
            return "The right drawer sits below the bottles on Chloe's bedside chest."
        end,
    })
    register("E4_2B_Garage_LD", "LiSInteractionActor_E4Drawer03_4", {
        facts = {"E4_2B_Garage_E4Drawer03_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger then return "Rows of disc cases stand on edge inside the drawer." end
            return "The left drawer of the black cabinet sits beneath the snow globes."
        end,
    })
    register("E4_2B_Garage_LD", "LiSInteractionActor_PhotoAlbum_2", {
        facts = {"E4_2B_Garage_PhotoAlbum_Look01_Triggered", "E4_2B_Garage_PhotoAlbum_Take01_Triggered"},
        description = function(read, trigger)
            if trigger == "E4_2B_Garage_PhotoAlbum_Take01_Triggered" then
                return "Max picks up Chloe's burgundy photo album."
            end
            return "Four snapshots and a blue ribbon decorate a burgundy album beside the books."
        end,
    })
    register("E4_2A_ChloeRoom_LD", "LiSInteractionActor_MesuringMarks_25", {
        facts = {"E4_2A_ChloeRoom_MesuringMarks_Look01_Triggered"},
        description = function(_, trigger)
            local marks = "Nine height marks beside the window all say \"Chloe\"."
            if trigger then return marks .. " They climb from \"3 MONTHS\" to \"12.2.05\"." end
            return marks .. " From the bottom up, \"3 MONTHS\", \"14 MONTHS\", \"25 MONTHS\", \"7.6.2000\", \"2.1.2001\", \"3.24.03\", \"3.21.04\", \"7.11.05\", \"12.2.05\"."
        end,
    })
    register("E4_2A_Bathroom_LD", "LiSInteractionActor_Cabinet01_42", {
        facts = {"E4_2A_Bathroom_Cabinet01_Interact01_Triggered", "E4_2A_Bathroom_Cabinet01_Interact03_Triggered"},
        description = function(read, trigger)
            if trigger then return "A white bottle with green stripes stands beside a yellow lighter." end
            return "A pair of brown, glass-fronted doors covers the shelves above the sink."
        end,
    })
    register("E4_2A_Bathroom_LD", "LiSInteractionActor_Drawer02_0", {
        facts = {"E4_2A_Bathroom_Drawer02_Interact01_Triggered", "E4_2A_Bathroom_Drawer02_Interact03_Triggered"},
        description = function(read, trigger)
            if trigger then return "Two small bottles lie on folded white towels." end
            return "A wooden drawer with a round knob sits just below the sink."
        end,
    })
    register("E4_2A_Bathroom_LD", "LiSInteractionActor_LightSwitch_35", {
        facts = {"E4_2A_Bathroom_LightSwitch_Interact01_Triggered", "E4_2A_Bathroom_LightSwitch_Interact02_Triggered"},
        description = function(read, trigger)
            local state = read("E4_2A_Bathroom_LightsON")
            if state == nil then return end
            if trigger == "E4_2A_Bathroom_LightSwitch_Interact01_Triggered" and state then
                return "Light fills the bathroom."
            end
            if trigger == "E4_2A_Bathroom_LightSwitch_Interact02_Triggered" and not state then
                return "The bathroom goes dark."
            end
            if state then return "The bathroom lights are on. The switch is beside the door." end
            return "The bathroom is dark. A light switch sits just inside the doorway."
        end,
    })
    register("E4_2A_Bathroom_LD", "LiSInteractionActor_MedecineCabinet01_3", {
        facts = {"E4_2A_Bathroom_MedecineCabinet01_Interact01_Triggered", "E4_2A_Bathroom_MedecineCabinet01_Interact03_Triggered"},
        description = function(read, trigger)
            if trigger == "E4_2A_Bathroom_MedecineCabinet01_Interact01_Triggered" then
                return "Max takes a syringe from the shelf and shuts the cabinet."
            end
            if trigger == "E4_2A_Bathroom_MedecineCabinet01_Interact03_Triggered" then
                return "The left door swings open above the toilet."
            end
            return "A white cabinet door covers the left half of the shelves above the toilet."
        end,
    })
    register("E4_2A_Bathroom_LD", "LiSInteractionActor_MedecineCabinet02_2", {
        facts = {"E4_2A_Bathroom_MedecineCabinet02_Interact01_Triggered", "E4_2A_Bathroom_MedecineCabinet02_Interact03_Triggered"},
        description = function(read, trigger)
            if trigger then return "Bottles, boxes and a pack of tissues crowd the white shelves." end
            return "The right-hand door has a curved metal handle on its inner edge."
        end,
    })
    -- The 3A action reuses the 3C trigger. The reader scopes it to this
    -- world. MusicOn also fires automatically as Max sits on the bed.
    register("E4_3A_ChloeRoom_LD", "LiSInteractionActor_HIFI_2", {
        facts = {"E4_3C_ChloeRoom_HiFi_Interact01_Triggered"},
        description = function(read, trigger)
            if trigger then return "Max switches on the stereo beside the desk." end
            return "A silver stereo sits between two black speakers beneath the sloping ceiling."
        end,
    })
    register("E4_3A_Corridor_LD", "LiSInteractionActor_BlueBird_0", {
        facts = {},
        description = function(read)
            if read("BirdSpot1") == true then return "A blue jay perches on top of the shower enclosure." end
            if read("BirdSpot3") == true then return "The blue jay perches on the top shelf above the books on the landing." end
            if read("BirdSpot2") == true then return "The blue jay perches on the dark wooden banister above the stairs." end
        end,
    })
    register("E4_3A_ChloeRoom_LD", "LiSInteractionActor_ChloeRoomDoor_3", {
        facts = {},
        description = function(_, _, room)
            if room == "E4_3A_Corridor_LD" then
                return "A red sign on Chloe's bedroom door reads “WRONG WAY” in white capitals."
            end
            return "A red poster on the bedroom door shows a masked singer. It reads \"DEATH ON DEMAND\" and \"LONDON TOKYO MIAMI\". Above the door, someone wrote “one day your life will flash\nbefore your eyes”. To the left, “THINK LIKE\nA MAN”."
        end,
    })
    register("E4_5A_Corridor_LD", "LiSInteractionActor_NathanDoorEntry_4", {
        facts = {},
        description = function(_, _, room)
            if room == "E4_5A_NathanRoom_LD" then
                return "Nathan's diploma hangs on the wall to the right of the plain brown door."
            end
            return "The plain brown door has a small black number plate, 111. A fire extinguisher hangs beside it."
        end,
    })
    register("E4_3A_Corridor_LD", "LiSInteractionActor_Window_32", {
        facts = {
            "E4_3A_Corridor_Window_Look01_Triggered",
            "E4_3A_Corridor_Window_Interact01_Triggered",
            "E4_3A_Corridor_Window_Interact02_Triggered",
        },
        description = function(read, trigger)
            local state = read("E4_3A_Corridor_WindowOpen")
            if state == nil then return end
            if trigger == "E4_3A_Corridor_Window_Interact01_Triggered" and state then
                return "Max lifts the lower pane of the hall window."
            end
            if trigger == "E4_3A_Corridor_Window_Interact02_Triggered" and not state then
                return "Max slides the window shut."
            end
            if state then return "The lower pane is raised, leaving an opening above the sill." end
            return "The landing window is shut. Through the glass, a tall evergreen rises above the rooftops."
        end,
    })
    register("E4_3A_Bathroom_LD", "LiSInteractionActor_LightSwitch_3", {
        facts = {"E4_3A_Bathroom_LightSwitch_Interact01_Triggered", "E4_3A_Bathroom_LightSwitch_Interact02_Triggered"},
        description = function(read, trigger)
            local state = read("E4_3A_Bathroom_LightsON")
            if state == nil then return end
            if trigger == "E4_3A_Bathroom_LightSwitch_Interact01_Triggered" and state then
                return "Light fills the bathroom."
            end
            if trigger == "E4_3A_Bathroom_LightSwitch_Interact02_Triggered" and not state then
                return "The bathroom goes dark."
            end
            if state then return "The bathroom lights are on. The switch is beside the door." end
            return "The bathroom is dark. A light switch sits just inside the doorway."
        end,
    })
    register("E4_3A_Bathroom_LD", "LiSInteractionActor_Sink_41", {
        facts = {"E4_3A_Bathroom_Sink_Look01_Triggered", "E4_3A_Bathroom_Sink_Interact01_Triggered"},
        description = function(read, trigger)
            if trigger == "E4_3A_Bathroom_Sink_Interact01_Triggered" then
                return "Max cups water in both hands and splashes her face."
            end
            return "Toothbrushes, toothpaste and little bottles crowd the narrow rim of the sink."
        end,
    })
    register("E4_3B_LivingRoom_LD", "LiSInteractionActor_BrokenClock_6", {
        facts = {
            "E4_3B_LivingRoom_BrokenClock_Look01_Triggered",
            "E4_3B_LivingRoom_BrokenClock_Interact01_Triggered",
            "E4_3B_LivingRoom_BrokenClock_Look02_Triggered",
        },
        description = function(read, trigger)
            if trigger == "E4_3B_LivingRoom_BrokenClock_Interact01_Triggered" then
                return "Max taps the clock. A red ladybug flies off the dial and the hands move again."
            end
            local state = read("E4_3B_LadybugGone")
            if state == nil then return end
            if state then return "The clock beside the fireplace is ticking again." end
            return "The round clock beside the fireplace has stopped just before quarter past nine."
        end,
    })
    register("E4_3B_LivingRoom_LD", "LiSInteractionActor_Door01_4", {
        facts = {"E4_3B_LivingRoom_Door01_Interact01_Triggered", "E4_3B_LivingRoom_Door01_Interact02_Triggered"},
        description = function(read, trigger)
            if trigger then return "Max opens the garage door from inside." end
            return "A plain door on the garage side of the wall leads back into the front hall."
        end,
    })
    register("E4_3B_LivingRoom_LD", "LiSInteractionActor_Door02_5", {
        facts = {"E4_3B_LivingRoom_Door02_Interact01_Triggered"},
        description = function(read, trigger)
            if trigger then return "The door stays shut." end
            return "A pale door in the front hall leads into the garage."
        end,
    })
    register("E4_3B_LivingRoom_LD", "LiSInteractionActor_KitchenTV_6", {
        facts = {"E4_3B_LivingRoom_KitchenTV_Look01_Triggered", "E4_3B_LivingRoom_KitchenTV_Look02_Triggered"},
        description = function(read)
            local state = read("E4_3B_LivingRoom_LD_KitchenTVOn")
            if state == nil then return end
            if state then return "A news report on the little kitchen TV shows a stranded whale." end
            return "The small black TV on the kitchen counter has a blank screen."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_BigLockers_1", {
        facts = {"E4_3B_Garage_BigLockers_Look01_Triggered"},
        description = function(read)
            local state = read("E4_3B_Garage_LD_LockerOpened")
            if state == nil then return end
            if state then return "The bar no longer seals the bank of gray lockers." end
            return "A metal bar spans several gray locker doors. A brass padlock secures one end."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_CHDavid_1", {
        facts = {"E4_3B_Garage_CHDavid_Look01_Triggered"},
        description = function(read)
            local state = read("E4_3B_LivingRoom_LD_DavidAwayFromDesk")
            if state == nil then return end
            if state then return "David has left his workbench and gone across the garage to the fuse box." end
            return "David leans over the workbench, his sleeves rolled up."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_CrowBar_0", {
        facts = {"E4_3B_Garage_Crowbar_Take01_Triggered"},
        description = function(read, trigger)
            if trigger then return "Max picks up the crowbar." end
            return "A long red crowbar lies across the wooden workbench beside the tools."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_FuseBox_3", {
        facts = {"E4_3B_Garage_FuseBox_Look01_Triggered", "E4_3B_Garage_FuseBox_Interact01_Triggered"},
        description = function(read, trigger)
            if trigger == "E4_3B_Garage_FuseBox_Interact01_Triggered" then
                return "Max trips the fuse. David’s lamp goes out and the fan stops."
            end
            return "A yellow triangle marks a white metal fuse box mounted high on the garage wall."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_Locker02_0", {
        facts = {
            "E4_3B_Garage_Locker02_Look01_Triggered",
            "E4_3B_Garage_Locker02_Look02_Triggered",
        },
        description = function()
            return "Four numbered wheels sit side by side on the brass padlock."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_LockerKey_3", {
        facts = {
            "E4_3B_Garage_LockerKey_Look01_Triggered",
            "E4_3B_Garage_LockerKey_Take01_Triggered",
            "E4_3B_Garage_LockerKey_Interact01_Triggered",
            "E4_3B_Garage_LockerKey_Interact02_Triggered",
            "E4_3B_Garage_LockerKey_Look03_Triggered",
        },
        description = function(read, trigger)
            if trigger == "E4_3B_Garage_LockerKey_Take01_Triggered" then
                return "Max snatches the keys."
            end
            if trigger == "E4_3B_Garage_LockerKey_Interact01_Triggered" then
                return "Max reaches for the keys. David turns on her and she lowers her eyes."
            end
            if trigger == "E4_3B_Garage_LockerKey_Interact02_Triggered" then
                return "Max looks down, leaving the keys on the workbench."
            end
            return "A bunch of keys lies on the workbench near the radio."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_Nest_6", {
        facts = {"E4_3B_Garage_Nest_Look02_Triggered", "E4_3B_Garage_Nest_Look03_Triggered", "E4_3B_Garage_Nest_Look04_Triggered"},
        description = function(read)
            local state = read("E4_3B_Garage_PlankMoved")
            if state == nil then return end
            if state then return "Small blue eggs lie exposed in a nest of twigs on the shelf." end
            return "A sloping plank partly hides a twig nest on the shelf by the garage door. Small blue eggs show through the gap."
        end,
    })
    register("E4_3B_Garage_LD", "LiSInteractionActor_Plank_1", {
        facts = {"E4_3B_Garage_Plank_Look01_Triggered", "E4_3B_Garage_Plank_Interact01_Triggered", "E4_3B_Garage_Plank_Interact02_Triggered"},
        description = function(read, trigger)
            local state = read("E4_3B_Garage_PlankMoved")
            if state == nil then return end
            if trigger == "E4_3B_Garage_Plank_Interact01_Triggered" and state then
                return "Max slides the plank aside, exposing the nest."
            end
            if trigger == "E4_3B_Garage_Plank_Interact02_Triggered" and not state then
                return "Max slides the plank back over the nest."
            end
            if state then return "The plank stands to one side of the nest." end
            return "A long plank leans diagonally across the front of the nest."
        end,
    })
    register("E4_5B_CampusB_LD", "LiSInteractionActor_CHSquirrelM_14", {
        facts = {"E4_5B_CampusB_CHSquirrelM_Look01_Triggered", "E4_5B_CampusB_CHSquirrelM_Look02_Triggered"},
        description = function(read)
            local state = read("E4_5B_SquirrelMReady")
            if state == nil then return end
            if state then return "A lone squirrel sits on the patch of lawn in front of Samuel's bench." end
            return "A gray squirrel is tucked into the grass near a tree."
        end,
    })
    register("E4_5B_CampusB_LD", "LiSInteractionActor_PermitPanel_3", {
        facts = {"E4_5B_CampusB_PermitPanel_Look01_Triggered"},
        description = function(read, trigger)
            local permit = [[The sign reads "BUILDING PERMIT" and "ACCESSIBILITY UPGRADES". Below are "DONATORS Parents Of BLACKWELL" and "SUPERVISOR Principal Ray WELLS". ]]
            local detail = trigger and "" or [[ The logos read "ARKADIA CONSTRUCTION" and "Blackwell Academy". The number is "31 081411 TD25 5WJC". On the wall beside it, a cartoon face scowls between the lines "ALYSSA Y U PLAY HARD TO GET" and "WHEN U ALREADY HARD TO WANT".]]
            if read("E3_2A_Take_Money") == true then
                return permit..[[In red beside "START / DUE", "Delayed until further notice".]]..detail
            end
            if read("E3_2A_Dont_Take_Money") == true then
                return permit..[[The last line reads "START / DUE Oct 18 / Oct 25".]]..detail
            end
        end,
    })
    register("E4_5A_Corridor_LD", "LiSInteractionActor_ToiletPaper_6", {
        facts = {"E4_5A_Corridor_ToiletPaper_Look01_Triggered"},
        description = function(_, trigger)
            local paper = "Toilet paper trails from a roll across the floor near the men's room."
            if trigger then return paper end
            return paper.." The door reads “DORM THINK TANK” and “Welcome 2 BLACKSMELL”. Arrows point from “sit n' shit” to a drawing of poop. Beside a wine glass, “bukowski rules”. Below it, “FREE GLORY HOLE”."
        end,
    })
    register("E4_5A_Corridor_LD", "LiSInteractionActor_Door109Slate_22", {
        facts = {
            "E4_5A_Corridor_Door109Slate_Look01_Triggered",
            "E4_5A_Corridor_Door109Slate_Look03_Triggered",
            "E4_5A_Corridor_WarrenSlateChanged",
        },
        description = function(read)
            local state = read("E4_5A_Corridor_WarrenSlateChanged")
            if state == nil then return end
            if state then return "By 109, Max has written \"Are you made of copper and tellurium? Because you're\" above two boxes numbered 29 and 52. The element symbols C U and T E spell \"cute\". A smiley face sits in the corner." end
            return "A Stephen Hawking quote in blue by 109 reads \"There is no unique picture of reality\"."
        end,
    })
    local function projection(read)
        local used = read("E4_5A_NathanRoom_ComputerUsed")
        if used == nil then return "" end
        if used then return " Nathan's inbox fills the screen above the couch." end
        return " Black and white images flicker across the screen above the couch."
    end
    register("E4_5A_NathanRoom_LD", "LiSInteractionActor_Computer_4", {
        facts = {"E4_5A_NathanRoom_Computer_Look01_Triggered"},
        description = function(read)
            return "A wide monitor, keyboard and mouse take up most of a white desk by the window." .. projection(read)
        end,
    })
    register("E4_5A_NathanRoom_LD", "LiSInteractionActor_Projector_11", {
        facts = {"E4_5A_NathanRoom_Projector_Look01_Triggered"},
        description = function(read)
            return "A projector hangs from the ceiling over the bed." .. projection(read)
        end,
    })
    register("E4_5A_NathanRoom_LD", "LiSInteractionActor_Couch_0", {
        facts = {},
        description = function(read)
            local state = read("E4_5A_NathanRoom_PhoneFound")
            if state == nil then return end
            if state then return "The black leather couch has been pulled away from the wall beneath the screen." end
            return "A black leather couch sits beneath the projection screen between tall speakers."
        end,
    })
    register("E4_5A_NathanRoom_LD", "LiSInteractionActor_Mp3Player_2", {
        facts = {"E4_5A_NathanRoom_Mp3Player_Interact01_Triggered"},
        description = function(read, trigger)
            if trigger then return "The blue display lights up on \"TRACK 01\". Whale calls play." end
            return "A round black music dock and headphones sit on the low cabinet by the bed. Above them a poster reads “TUMOR DYSTROPHY”."
        end,
    })
    register("E4_4A_Beach_LD", "LiSInteractionActor_CHChloe_1", {
        facts = {"E4_4A_Beach_CHChloe_Look01_Triggered"},
        description = function(read, trigger)
            -- Speak can keep Chloe in the scanner during a forced rewind,
            -- well after the game has stopped her waiting pose and Look.
            if read("E4_4A_Beach_InteractionOff") == true then
                if trigger then return end
                if read("E4_4A_Beach_MeetingDoneOnce") and not read("Chloe_End") then
                    local dead = read("E4_4A_FrankDead")
                    local alive = read("E4_4A_FrankAlive_Friend") or read("E4_4A_FrankAlive_Foe")
                    if dead == true and alive == false then
                        return "Chloe waits in the cab of her pickup. The passenger door stands open."
                    elseif dead == false and alive == true then
                        return "Chloe waits beside her pickup at the far end of the lot, arms at her sides."
                    end
                end
                return "Chloe wears a black jacket and a dark knit cap over her bright blue hair."
            end
            return "Chloe waits with her arms crossed under the RV's awning, facing Max."
        end,
    })
    -- Both dog actors can appear during the forced rewind. Recheck the
    -- outcome even for a queued Look or repeat from before a rewind.
    local function pompidou(read)
        if read("E4_4A_Beach_PompidouDead") == true then
            if read("E4_4A_FrankDead") == true then
                return "Beyond Frank’s boots, Pompidou lies on his side. Blood pools beneath his blue collar."
            end
            return "Pompidou lies motionless on his side beside the RV. Blood pools under his neck."
        end
    end
    register("E4_4A_Beach_LD", "LiSInteractionActor_Pompidou_3", {
        facts = {"E4_4A_Beach_Pompidou_Look01_Triggered"},
        description = pompidou,
    })
    register("E4_4A_Beach_LD", "LiSInteractionActor_Pompidou_17", {
        facts = {}, description = pompidou,
    })
    register("E4_4A_Beach_LD", "LiSInteractionActor_Frank_0", {
        facts = {"E4_4A_Beach_Frank_Look01_Triggered"},
        description = function(read)
            if read("E4_4A_FrankDead") == true then
                return "Frank lies on his back beside the RV steps, arms spread wide. Blood pools under his left shoulder."
            end
        end,
    })
    register("E4_4A_Beach_LD", "LiSInteractionActor_NoSwimmingSign_13", {
        facts = {"E4_4A_Beach_NoSwimmingSign_Look01_Triggered"},
        description = function(read, trigger)
            if trigger then return "A red and white sandwich board reads \"NO SWIMMING\". Below the closure notice, \"VIOLATORS WILL BE SUBJECTED TO A FINE AND/OR IMPRISONMENT.\"" end
            return "A red and white sandwich board reads \"NO SWIMMING. Due to recent coastal events, the Arcadia Bay City Council has closed the beaches to any wading surfing or swimming. This is for the safety of both the marine life and the public. VIOLATORS WILL BE SUBJECTED TO A FINE AND/OR IMPRISONMENT.\""
        end,
    })
    register("E4_4A_Beach_LD", "LiSInteractionActor_RVWindow01_0", {
        facts = {"E4_4A_Beach_RVWindow01_Look01_Triggered", "E4_4A_Beach_RVWindow01_Look02_Triggered"},
        description = function(read)
            local state = read("E1_3D_MIN_DirtyRV")
            if state == nil then return end
            if state then return "Taped sheets block the RV window. Max’s message, \"I’m so dirty\", and a face with a straight mouth still show in the grime." end
            return "Grime coats the RV window. Taped-up sheets cover the glass from inside."
        end,
    })
    register("E4_4A_Beach_LD", "LiSInteractionActor_WildLifeSign_6", {
        facts = {"E4_4A_Beach_WildLifeSign_Look01_Triggered"},
        description = function(read, trigger)
            if trigger then return "A green board titled \"Arcadia Bay Wildlife And You\" shows a deer, birds, wolves and bears. In large letters, \"Do Not Feed Any Animals In The Forest!\"" end
            return "A green board titled \"Arcadia Bay Wildlife And You\" shows a deer, birds, wolves and bears. \"Hello Oregon Nature Lovers! Within these woods you will find a variety of animals but that doesn't mean they're looking for you. Bears, snakes, coyotes, wolves can be very dangerous. Be Careful! Do Not Feed Any Animals In The Forest! Please stay on the trails and ask a Ranger if you need guidance.\""
        end,
    })
    register("E4_3C_ChloeRoom_LD", "LiSInteractionActor_CHChloe_1", {
        facts = {"E4_3C_ChloeRoom_CHChloe_Look01_Triggered", "E4_3C_ChloeRoom_CHChloe_Look02_Triggered"},
        description = function(read)
            local dead = read("E4_4A_FrankDead")
            if dead == false or read("E4_3C_ChloeCheeredUp") == true then
                return "Chloe sits at the desk facing the laptop, her back to the room."
            end
            if dead == true then
                return "Chloe sits on the edge of her bed with her head down and her arms wrapped around her knees."
            end
        end,
    })
    -- In 3C the action opens a choice of three artists. The choice
    -- description owns the close shot of the stereo's red display.
    register("E4_3C_ChloeRoom_LD", "LiSInteractionActor_HIFI_0", {
        facts = {},
        description = function()
            return "A red display glows on the stereo between the desk and the TV."
        end,
    })
    register("E4_3C_ChloeRoom_LD", "LiSInteractionActor_NathanPickLock_0", {
        facts = {},
        description = function(read)
            local state = read("E4_3C_PhoneUnlocked")
            if state == nil then return end
            if state then return "Nathan's phone is unlocked. Messages appear in colored bubbles on its blue screen." end
            return "The phone is pinned beside Nathan's file, scribbled numbers and the card that held a SIM."
        end,
    })
    register("E4_6A_OldFarm_LD", "LiSInteractionActor_Bird01_1", {
        facts = {},
        description = function(read)
            if read("E4_6A_OldFarm_BirdFailPhoto") == true then
                return "The bird has flown away. Its perch on the wooden fence beside the barn is empty."
            end
            return "A little yellow and brown bird perches on a fence post with its tail sticking straight out."
        end,
    })
    register("E4_6A_OldFarm_LD", "LiSInteractionActor_OldMotor_4", {
        facts = {},
        description = function(read)
            local tied = read("E4_6A_OldFarm_Hook02Attached")
            if tied then return "The rope is hooked to the green motor jutting out over the edge of the loft." end
            return "A heavy green motor with a spoked wheel sticks out over the edge of the loft above Max."
        end,
    })
    register("E4_6A_OldFarm_LD", "LiSInteractionActor_OldMotor2_0", {
        facts = {"E4_6A_OldFarm_OldMotor2_Look01_Triggered"},
        description = function(read)
            local line = "The green motor sits upright on the lower platform. Its flat top is just below the lip of the loft."
            if read("E4_6A_OldFarm_Hook02Attached") then return line .. " The rope is still hooked to it." end
            return line
        end,
    })
    register("E4_6A_OldFarm_LD", "LiSInteractionActor_OldMotor3_5", {
        facts = {"E4_6A_OldFarm_OldMotor3_Look01_Triggered"},
        description = function(read)
            local state = read("E4_6A_OldFarm_Hook02Attached")
            if state == nil then return end
            if state then return "The rope runs from the pulley to the heavy green motor at the edge of the loft." end
            return "A bulky green motor with a large spoked wheel sits at the very edge of the loft."
        end,
    })
    -- Both failed pushes expose this actor. Only the upper hook
    -- distinguishes the motor hanging from the one on the floor.
    register("E4_6A_OldFarm_LD", "LiSInteractionActor_OldMotor4_1", {
        facts = {"E4_6A_OldFarm_OldMotor4_Look01_Triggered"},
        description = function(read)
            local tied = read("E4_6A_OldFarm_Hook02Attached")
            if tied == nil then return end
            if tied then
                return "The green motor hangs from the rope below the loft. The padlock is still in place."
            end
            return "The green motor lies on its side on the barn floor. The padlock is still in place."
        end,
    })
    register("E4_6A_OldFarm_LD", "LiSInteractionActor_Padlock_34", {
        facts = {"E4_6A_OldFarm_Padlock_Look01_Triggered"},
        description = function(read)
            local state = read("E4_6A_OldFarm_Hook01Attached")
            if state == nil then return end
            if state then return "The rope slopes down from the pulley to a hook caught through the padlock on the hatch." end
            return "A thick metal padlock holds the hatch shut at floor level."
        end,
    })
    register("E4_6A_DarkRoom_LD", "LiSInteractionActor_CupBoard01_27", {
        facts = {"E4_6A_DarkRoom_Cupboard01_Interact01_Triggered"},
        description = function(read, trigger)
            if trigger then return "The sliding panel reveals shelves of electronics. A blue display glows on a stereo." end
            return "A tall gray cupboard with sliding doors stands behind the couch."
        end,
    })
    register("E4_8B_Pool_LD", "LiSInteractionActor_CHAlyssa_2", {
        -- Max's thought and the voices on the deck can cover the whole
        -- fall. The sitting pose starts only when the fall has finished.
        facts = {"E4_8B_Pool_CHAlyssa_Look01_Triggered", "E4_8B_Pool_CHAlyssa_Look02_Triggered",
            "E4_8B_AlyssaFallLoopON"},
        description = function(read)
            if read("E4_8B_AlyssaFallLoopON") == true then
                return "Soaked after a pool noodle knocked her in, Alyssa sits hunched on the edge with her legs in the water."
            end
            if read("E4_8B_AlyssaWarnedLoopON") == true then
                return "In a purple top and striped sleeves, Alyssa dances on the deck, swinging her arms."
            end
            return "Alyssa stands barefoot at the pool's edge. Behind her, two boys swing yellow pool noodles."
        end,
    })
    register("E4_8B_Pool_LD", "LiSInteractionActor_CHBrooke_4", {
        facts = {"E4_8B_Pool_CHBrooke_Look01_Triggered", "E4_8B_Pool_CHBrooke_Look02_Triggered", "E4_8B_Pool_CHBrooke_Look03_Triggered"},
        description = function(read)
            local state = read("E4_5B_MIN_DanielVortex")
            if state == nil then return end
            if state then return "Brooke looks down at her phone beside Daniel at the drinks table. Her dark hair is tied in a high ponytail." end
            return "Brooke stands alone at the drinks table, looking down through her thick glasses at her phone."
        end,
    })
end

return M
