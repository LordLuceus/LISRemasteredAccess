local M = {}

-- Empty fact lists provide Home only. Travel, conversations, timed scenes and
-- picture viewers keep their own speech when the player acts.
M.fixed = {
    E3_1A_Corridor_LD = {
        {"LiSInteractionActor_Corridor_1", {},
            "Victoria's door is across the hall from Max's, beside a blue-framed slate."},
        {"LiSInteractionActor_VictoriaSlate_13", {"E3_1A_Corridor_VictoriaSlate_Look01_Triggered"},
            "Victoria's blue-framed slate reads \"Wherever you go, there I am.\""},
        {"LiSInteractionActor_DeathShrine_27", {"E3_1A_Corridor_DeathShrine_Look01_Triggered"},
            "At the foot of Kate's door, candles and flowers surround a framed photograph of her smiling."},
        {"LiSInteractionActor_MPA01_2", {"E3_1A_Corridor_MPA01_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
        {"LiSInteractionActor_MPA02_4", {"E3_1A_Corridor_MPA02_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
        {"LiSInteractionActor_MPA03_5", {"E3_1A_Corridor_MPA03_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
    },
    E3_1A_MaxRoom_LD = {
        {"LiSInteractionActor_Maxroom_1", {},
            "Room 219 has a dark red door with a small number plate."},
        {"LiSInteractionActor_Halogen_24", {},
            "A tall, thin floor lamp stands next to the rabbit cage."},
        {"LiSInteractionActor_Mirror_7", {"E3_1A_MaxRoom_Mirror_Interact01_Triggered", "E3_1A_MaxRoom_Mirror_Interact02_Triggered"},
            "The mirror hangs beside the bedroom door."},
        {"LiSInteractionActor_Windows_2", {"E3_1A_MaxRoom_Window_Look01_Triggered"},
            "The tall panes of Max's dorm window look out into the night."},
        {"LiSInteractionActor_HIFI_3", {"E3_1A_MaxRoom_HIFI_Look01_Triggered"},
            "A speaker grille and a row of small controls fill the front of Max's stereo."},
        {"LiSInteractionActor_MaxLaptop_1", {"E3_1A_MaxRoom_MaxLaptop_Look01_Triggered"},
            "Max's open laptop sits on her desk under the notes pinned to the wall."},
        {"LiSInteractionActor_NathanGraffiti_3", {"E3_1A_MaxRoom_NathanGraffiti_Look01_Triggered"},
            "Red paint runs down the wall from the words \"NOBODY MESSES WITH ME BITCH.\""},
        {"LiSInteractionActor_Rabbit_2", {"E3_1A_MaxRoom_Rabbit_Look01_Triggered", "E3_1A_MaxRoom_Rabbit_Look02_Triggered"},
            "Kate's white rabbit crouches in the wire cage, ears upright."},
        {"LiSInteractionActor_Bed_9", {"E3_1A_MaxRoom_Bed_Look01_Triggered"},
            "Snapshots cover the wall alongside Max's bed. A string of round paper lanterns hangs above them."},
    },
    E3_1B_CampusB_LD = {
        {"LiSInteractionActor_Bench_0", {},
            "A red wooden bench faces the path across the lawn."},
        {"LiSInteractionActor_JanitorDoor_1", {},
            "The door leads into Samuel's small shed at the edge of the courtyard."},
        {"LiSInteractionActor_GirlStuff_12", {"E3_1B_CampusB_GirlStuff_Look01_Triggered"},
            "A purple and gold scarf lies crumpled beside a wheel in Samuel's shed."},
        {"LiSInteractionActor_BrokenLamp_3", {"E3_1B_CampusB_BrokenLamp_Look01_Triggered"},
            "One lamppost stands dark against the glow of the other lamps in the mist."},
        {"LiSInteractionActor_Totem_1", {"E3_1B_CampusB_Totem_Look01_Triggered"},
            "Faces are carved one above the other in the dark wooden pole. A pair of large outlined eyes looks out from the top."},
        {"LiSInteractionActor_Cardboard_1", {"E3_1B_CampusB_Cardboard_Look01_Triggered"},
            "A cardboard box sits among the supplies in Samuel's shed."},
        {"LiSInteractionActor_Drawers_8", {"E3_1B_CampusB_Drawers_Look01_Triggered"},
            "Small drawers divide the hardware organizer into compartments for nuts and bolts."},
        {"LiSInteractionActor_Squirrel_1", {"E3_1B_CampusB_Squirrel_Look01_Triggered"},
            "The squirrel's bushy tail curls up behind its small body."},
        {"LiSInteractionActor_ToolBox_14", {"E3_1B_CampusB_Toolbox_Look01_Triggered"},
            "A carrying handle runs across the top of Samuel's tool case."},
        {"LiSInteractionActor_CHPrincipal_3", {"E3_1B_CampusB_CHPrincipal_Look01_Triggered", "E3_1B_CampusB_CHPrincipal_Look02_Triggered"},
            "In a dark suit and tie, Principal Wells lingers at the steps to the dormitory."},
        {"LiSInteractionActor_KateSuicideTraces_1", {"E3_1B_CampusB_KateSuicideTraces_Look01_Triggered"},
            "Small candles spell KATE on the pavement. Her portrait, sunflowers and messages are propped against the building."},
    },
    E3_2A_SciClass_LD = {
        {"LiSInteractionActor_SugarPowder1_5", {"E3_2A_SciClass_SugarPowder1_Take02_Triggered"},
            "A white box marked \"CASTER SUGAR\" sits near the exam papers. A cake is pictured on the front."},
        {"LiSInteractionActor_WarrensExam_8", {},
            "Warren's exam lies on the lab counter beside the other papers."},
        {"LiSInteractionActor_SodiumChlorate_1", {"E3_2A_SciClass_SodiumChlorate_Look01_Triggered"},
            "The weed killer sits high on top of the cabinet beside the skeleton."},
        {"LiSInteractionActor_Desk2_3", {"E3_2A_SciClass_Desk2_Look01_Triggered"},
            "White lettering on the desk reads \"MAX TAKES SHITTY SELFIES,\" with \"SHITTY\" boxed in. A strip of tape reads \"I had sex w/ ur mom.\""},
        {"LiSInteractionActor_Blackboard_1", {"E3_2A_SciClass_Blackboard_Look01_Triggered"},
            "A white chalk diagram shows the large intestine wrapped around the coils of the small intestine."},
        {"LiSInteractionActor_Closet01_2", {"E3_2A_SciClass_Closet01_Look01_Triggered"},
            "A bank of upper cupboards hangs above the lab counter."},
        {"LiSInteractionActor_Closet02_3", {"E3_2A_SciClass_Closet02_Look01_Triggered"},
            "A tall cupboard door covers the science supply shelves."},
        {"LiSInteractionActor_PeriodicTable_0", {"E3_2A_SciClass_PeriodicTable_Look01_Triggered"},
            "The element symbols fill a grid of small boxes on the periodic table."},
        {"LiSInteractionActor_SciencePoster_2", {"E3_2A_SciClass_SciencePoster_Look01_Triggered"},
            "The poster reads \"Science is art and art is science.\" Da Vinci's flying machine and a man inside a circle are drawn underneath."},
        {"LiSInteractionActor_Aquarium_1", {"E3_2A_SciClass_Aquarium_Look01_Triggered"},
            "The glass tank stands on a counter against the wall of the dark lab."},
        -- The timed Skeleton_Look scene describes the cigarette. Keep Home available.
        {"LiSInteractionActor_Skeleton_2", {},
            "A life-size model skeleton hangs from a stand in the science classroom."},
    },
    E3_2A_PrinOffice_LD = {
        {"LiSInteractionActor_WhiskyBottle_4", {"E3_2A_PrinOffice_WhiskyBottle_Look01_Triggered"},
            "An amber whisky bottle with a dark label sits low beside the office shelves."},
        {"LiSInteractionActor_PrinLight_0", {},
            "A small shaded lamp stands on a side table in the principal's office."},
        {"LiSInteractionActor_Drawer01_15", {"E3_2A_PrinOffice_Drawer01_Interact01_Triggered"},
            "The top drawer sits at the left end of a row of pale filing cabinets."},
        {"LiSInteractionActor_Drawer02_16", {"E3_2A_PrinOffice_Drawer02_Interact01_Triggered"},
            "The second drawer from the left sits in the top row of the pale filing cabinets."},
        {"LiSInteractionActor_Drawer03_3", {"E3_2A_PrinOffice_Drawer03_Interact01_Triggered"},
            "The second drawer from the right sits in the top row of the pale filing cabinets."},
        {"LiSInteractionActor_Drawer04_4", {"E3_2A_PrinOffice_Drawer04_Interact01_Triggered"},
            "The top drawer sits at the right end of a row of pale filing cabinets."},
        {"LiSInteractionActor_Drawer1_17", {"E3_2A_PrinOffice_Drawer1_Interact01_Triggered"},
            "A shallow drawer sits under the counter near the wall of keys."},
        {"LiSInteractionActor_Drawer2_6", {"E3_2A_PrinOffice_Drawer2_Interact01_Triggered"},
            "A cardboard box sits on the counter above this shallow drawer."},
        {"LiSInteractionActor_FilesCabinet_0", {"E3_2A_PrinOffice_FilesCabinet_Interact01_Triggered"},
            "Folders stand side by side in the cabinet along the office wall."},
        {"LiSInteractionActor_BronzeHawk_6", {"E3_2A_PrinOffice_BronzeHawk_Look01_Triggered"},
            "A bronze bird of prey perches on the desk in front of a framed photograph."},
        {"LiSInteractionActor_CupBoard02_10", {"E3_2A_PrinOffice_Cupboard02_Look02_Triggered"},
            "Worn brown hardbacks stand together on the shelf."},
        {"LiSInteractionActor_Cupboard_1", {"E3_2A_PrinOffice_Cupboard_Look01_Triggered"},
            "The wall locker has a tall metal door."},
        {"LiSInteractionActor_Files04_10", {"E3_2A_PrinOffice_Files04_Look02_Triggered"},
            "Loose documents stick out from a pile of folders."},
        {"LiSInteractionActor_Files05_11", {"E3_2A_PrinOffice_Files05_Look02_Triggered"},
            "Turquoise binders stand spine out, with labels and round finger holes."},
        {"LiSInteractionActor_Files06_9", {"E3_2A_PrinOffice_Files06_Look02_Triggered"},
            "The old books have dark covers and rubbed edges."},
        {"LiSInteractionActor_Files07_1", {"E3_2A_PrinOffice_Files07_Look01_Triggered"},
            "Photographs peek out of a buff folder with a folded flap."},
        {"LiSInteractionActor_Framing01_12", {"E3_2A_PrinOffice_Framing01_Look01_Triggered"},
            "Brown patches spread like puddles across the framed painting."},
        {"LiSInteractionActor_Framing02_14", {"E3_2A_PrinOffice_Framing02_Look01_Triggered"},
            "Blurred gray shapes fill the picture inside its frame."},
        {"LiSInteractionActor_HoldenCaulfieldHat_2", {"E3_2A_PrinOffice_HoldenCaulfieldHat_Look01_Triggered"},
            "The red hunting cap has thick, tan fur lining its earflaps."},
        {"LiSInteractionActor_KeysBoard_0", {"E3_2A_PrinOffice_KeysBoard_Look01_Triggered", "E3_2A_PrinOffice_KeysBoard_Look02_Triggered"},
            "Rows of numbered hooks hold keys with colored tags. Some hooks are empty."},
        {"LiSInteractionActor_MaxFischerHat_3", {"E3_2A_PrinOffice_MaxFischerHat_Look01_Triggered"},
            "A bright red beret has a flat, round crown."},
        {"LiSInteractionActor_Desk_3", {"E3_2A_PrinOffice_Desk_Look02_Triggered"},
            "A lamp shines onto the principal's desk. The tall leather chair stands between it and the bookcases."},
    },
    E3_3A_SwimPool_LD = {
        {"LiSInteractionActor_FloatingDummy_16", {"E3_3A_SwimPool_FloatingDummy_Look01_Triggered"},
            "The bright orange rescue dummy is on the floor beneath the pool light controls."},
        {"LiSInteractionActor_BoysDoor_0", {},
            "This door leads from the pool entrance hall into the boys' locker room."},
        {"LiSInteractionActor_GirlsDoor_2", {},
            "This door leads from the pool entrance hall into the girls' locker room."},
        {"LiSInteractionActor_Trophies_3", {"E3_3A_SwimPool_Trophies_Look01_Triggered"},
            "Spotlights shine on three cups in front of an American flag. Shield-shaped plaques line the shelf below."},
        {"LiSInteractionActor_ObjectivesBoard_16", {"E3_3A_SwimPool_ObjectivesBoard_Look01_Triggered"},
            "The whiteboard reads \"Otter Goal Fall 2013: 1. Win. 2. Win. 3. Win.\" Three yellow notes are stuck to the right."},
        {"LiSInteractionActor_Flippers_12", {"E3_3A_SwimPool_Flippers_Look01_Triggered"},
            "Long swim fins are stowed together in a wheeled cart."},
        {"LiSInteractionActor_Floats_36", {"E3_3A_SwimPool_Floats_Look01_Triggered"},
            "A poolside trolley holds a stack of floats."},
        {"LiSInteractionActor_Graffiti01_33", {"E3_3A_SwimPool_Graffiti01_Look01_Triggered"},
            "Block letters on the tiles read \"OTTERS EAT BEAVERS.\""},
        {"LiSInteractionActor_Graffiti02_63", {"E3_3A_SwimPool_Graffiti02_Look01_Triggered"},
            "Blue capitals read \"RACHEL ABIDES.\""},
        {"LiSInteractionActor_Graffiti04_5", {"E3_3A_SwimPool_Graffiti04_Look01_Triggered"},
            "Thin lettering reads \"NO WORRIES, IT'S ALL BAD.\""},
        {"LiSInteractionActor_Graffiti05_68", {"E3_3A_SwimPool_Graffiti05_Look01_Triggered", "E3_3A_SwimPool_Graffiti05_Look02_Triggered"},
            [[In brown script, "Dear Kate, I Don't Care." Beneath it, the signature "God" is underlined.]]},
        {"LiSInteractionActor_Graffiti06_6", {"E3_3A_SwimPool_Graffiti06_Look01_Triggered"},
            "Three lines of blue capitals read \"VICTORIA CHASE RULEZ.\""},
        {"LiSInteractionActor_Graffiti07_10", {"E3_3A_SwimPool_Graffiti07_Look01_Triggered"},
            "An inscription reads \"I,\" then a red heart, then \"WARREN GRAHAM.\" A little cartoon face sits beside his underlined name."},
        {"LiSInteractionActor_Graffiti08_9", {"E3_3A_SwimPool_Graffiti08_Look01_Triggered"},
            "Red block letters read \"SEX ME UP.\""},
        {"LiSInteractionActor_Graffiti09_8", {"E3_3A_SwimPool_Graffiti09_Look01_Triggered"},
            "Black handwriting above the urinals reads \"Victoria loves the D.\""},
        {"LiSInteractionActor_Graffiti10_11", {"E3_3A_SwimPool_Graffiti10_Look01_Triggered"},
            "Scrawled in black and underlined, \"69 REASONS TO BANG RACHEL.\""},
        {"LiSInteractionActor_Graffiti11_12", {"E3_3A_SwimPool_Graffiti11_Look01_Triggered"},
            "The writing reads \"MAX IS A FEMINAZI.\" The last four letters are red and underlined."},
        {"LiSInteractionActor_HalloweenPumpkin_0", {"E3_3A_SwimPool_HalloweenPumpkin_Look01_Triggered"},
            "A small orange pumpkin has a short green stem."},
        {"LiSInteractionActor_Jacket_38", {"E3_3A_SwimPool_Jacket_Look01_Triggered"},
            "A red varsity jacket has tan sleeves and a large letter B on the chest."},
        {"LiSInteractionActor_Mirror02_1", {"E3_3A_SwimPool_Mirror02_Look01_Triggered"},
            "The locker-room mirror hangs against blue and white tiles by the soap dispenser."},
        {"LiSInteractionActor_Mirror_33", {"E3_3A_SwimPool_Mirror_Look01_Triggered"},
            "Max's reflection looks back at her from the rectangular mirror above the sinks."},
        {"LiSInteractionActor_MiscObject12_25", {"E3_3A_SwimPool_MiscObject12_Look01_Triggered"},
            "A small clear bag holds loose green leaves."},
        {"LiSInteractionActor_MiscObject13_26", {"E3_3A_SwimPool_MiscObject13_Look01_Triggered"},
            "A single sock lies by itself in the locker room."},
        {"LiSInteractionActor_MiscObject16_6", {"E3_3A_SwimPool_MiscObject16_Look01_Triggered"},
            "A narrow electronic cigarette has a small mouthpiece at one end."},
        {"LiSInteractionActor_MiscObject17_7", {"E3_3A_SwimPool_MiscObject17_Look01_Triggered"},
            "White stripes and the number 70 stand out against Zach's red jersey."},
        {"LiSInteractionActor_MiscObject18_14", {"E3_3A_SwimPool_MiscObject18_Look01_Triggered"},
            "The gray shark float has a white belly and a wide mouth full of pointed teeth."},
        {"LiSInteractionActor_MiscObject19_17", {"E3_3A_SwimPool_MiscObject19_Look01_Triggered"},
            "A brown stag's head is printed on the paper coffee cup."},
        {"LiSInteractionActor_OxygenKit_0", {"E3_3A_SwimPool_OxygenKit_Look01_Triggered"},
            "Black straps hold a yellow oxygen cylinder inside a red rescue bag."},
        {"LiSInteractionActor_PoolGlasses_62", {"E3_3A_SwimPool_PoolGlasses_Look01_Triggered", "E3_3A_SwimPool_PoolGlasses_Look02_Triggered"},
            "The swimming goggles have amber eyepieces and a dark strap."},
        {"LiSInteractionActor_RescueBoard_13", {"E3_3A_SwimPool_RescueBoard_Look01_Triggered"},
            "Handholds run along both sides of the flat board marked \"Rescue Board.\""},
        {"LiSInteractionActor_SoapDispenser02_0", {"E3_3A_SwimPool_SoapDispenser02_Look01_Triggered"},
            "A little pink liquid soap remains in the wall dispenser."},
        {"LiSInteractionActor_SoapDispenser_27", {"E3_3A_SwimPool_SoapDispenser_Look01_Triggered"},
            "The cream-colored dispenser by the sink holds pink liquid soap."},
        {"LiSInteractionActor_Towels_10", {"E3_3A_SwimPool_Towels_Look01_Triggered"},
            "Folded towels are stacked one on top of another."},
        {"LiSInteractionActor_Tshirts_16", {"E3_3A_SwimPool_Tshirts_Look01_Triggered"},
            "Faded blue and gray shirts hang side by side."},
        {"LiSInteractionActor_VendingMachine_1", {"E3_3A_SwimPool_Vendingmachine_Look01_Triggered"},
            "The red vending machine reads \"Ice Cold Drinks.\" Selection buttons line the side above the delivery slot."},
        {"LiSInteractionActor_LightControlCabinet_13", {"E3_3A_SwimPool_LightControlCabinet_Look01_Triggered"},
            "The controls for the pool lights are inside the lifeguard's office, off the pool deck."},
    },
    E3_5A_Bathroom_LD = {
        {"LiSInteractionActor_Tap_4", {"E3_5A_Bathroom_Tap_Interact01_Triggered"},
            "A pale sink is set into a wooden cabinet beneath a shelf of toiletries."},
        {"LiSInteractionActor_Mirror_20", {"E3_5A_Bathroom_Mirror_Look01_Triggered"},
            "Above the sink, the mirror shows Max in Rachel's red plaid shirt."},
        {"LiSInteractionActor_ChildishTowel_6", {"E3_5A_Bathroom_ChildishTowel_Look01_Triggered"},
            "A green towel printed with a skull and crossed bones hangs over the shower door."},
        {"LiSInteractionActor_Bird_2", {"E3_5A_Bathroom_Bird_Look01_Triggered"},
            "A little blue bird perches above the glass shower enclosure."},
        {"LiSInteractionActor_TeethBrush_1", {"E3_5A_Bathroom_TeethBrush_Look01_Triggered"},
            "The toothbrush stands beside the sink, below the mirrored cabinet."},
    },
    E3_5A_ChloeRoom_LD = {
        {"LiSInteractionActor_ChloeRoomDoor_1", {},
            "The bedroom door opens onto the upstairs landing beside the dresser."},
        {"LiSInteractionActor_Camera_1", {},
            "Max and Chloe lie side by side under the collage of pictures above the bed."},
        {"LiSInteractionActor_MusicInBed_0", {},
            "Morning light comes through the flag as Max and Chloe lie in bed."},
        {"LiSInteractionActor_DavidGun_1", {"E3_5A_ChloeRoom_DavidGun_Look01_Triggered"},
            "David's gun lies beside Chloe's bed, on the side nearest the window."},
        {"LiSInteractionActor_Drawer01_1", {},
            "This drawer belongs to the pale dresser beneath the round mirror."},
        {"LiSInteractionActor_Drawer02_10", {"E3_5A_ChloeRoom_Drawer02_Interact01_Triggered"},
            "The top drawer sits on the left under Chloe's blue desk. Yellow stickers line the shelves above it."},
        {"LiSInteractionActor_Bills_1", {"E3_5A_ChloeRoom_Bills_Look01_Triggered"},
            "Banknotes stick out of a brown envelope labeled \"Handicapped Fund.\""},
        {"LiSInteractionActor_CHChloe_2", {"E3_5A_ChloeRoom_CHChloe_Look01_Triggered", "E3_5A_ChloeRoom_CHChloe_Look02_Triggered"},
            "Chloe lounges on the bed in a black T-shirt and dark briefs. Her tattoo runs down her bare right arm."},
        {"LiSInteractionActor_HIFI_7", {"E3_5A_ChloeRoom_HiFi_Look01_Triggered", "E3_5A_ChloeRoom_HiFi_Look02_Triggered"},
            "Dark stereo components sit together with the speaker grille facing out."},
        {"LiSInteractionActor_Joint_3", {"E3_5A_ChloeRoom_Joint_Look01_Triggered", "E3_5A_ChloeRoom_Joint_Look02_Triggered", "E3_5A_ChloeRoom_Joint_Look03_Triggered", "E3_5A_ChloeRoom_Joint_Look04_Triggered"},
            "A thin roll of paper tapers at one end."},
        {"LiSInteractionActor_Laptop02_0", {"E3_5A_ChloeRoom_Laptop02_Look01_Triggered"},
            "Chloe's laptop sits open on her desk, with the keyboard facing the room."},
        {"LiSInteractionActor_MaxClothes_0", {"E3_5A_ChloeRoom_MaxClothes_Look01_Triggered", "E3_5A_ChloeRoom_MaxClothes_Look02_Triggered"},
            "Max's gray top and blue jeans lie together where she left her wet clothes."},
        {"LiSInteractionActor_ClosetDoor_5", {"E3_5A_ChloeRoom_Closet_Look01_Triggered", "E3_5A_ChloeRoom_Closet_Look02_Triggered", "E3_5A_ChloeRoom_Closet_Look03_Triggered", "E3_5A_ChloeRoom_Closet_Look04_Triggered", "E3_5A_ChloeRoom_Closet_Look05_Triggered"},
            "A pair of slatted closet doors stands opposite the bed."},
        {"LiSInteractionActor_RachelClothes_7", {"E3_5A_ChloeRoom_RachelClothes_Look01_Triggered"},
            "Rachel's red plaid shirt hangs among the clothes in Chloe's closet."},
    },
    E3_5B_Garden_LD = {
        {"LiSInteractionActor_DeadBird02_11", {"E3_5B_Garden_DeadBird02_Look01_Triggered"},
            "A small bird lies motionless in the grass, its wings spread."},
        {"LiSInteractionActor_DeadBird01_5", {"E3_5B_Garden_DeadBird01_Look01_Triggered"},
            "A small bird lies motionless in the grass, its wings spread."},
        {"LiSInteractionActor_DeadBirds_9", {"E3_5B_Garden_DeadBirds_Look01_Triggered"},
            "Three dead birds lie in a line on the lawn. Pale wings stick out of the grass."},
        {"LiSInteractionActor_Swing_10", {"E3_5B_Garden_Swing_Look01_Triggered"},
            "Two ropes suspend a single seat beneath the red swing frame."},
    },
    E3_6B_DinerPark_LD = {
        {"LiSInteractionActor_CHAlyssa_0", {},
            "Alyssa stands on the pavement between the road and the RV. Her hair is short and purple."},
        {"LiSInteractionActor_CHFisherman_11", {},
            "The bearded fisherman wears overalls over a green hooded shirt."},
        {"LiSInteractionActor_CHChloe_1", {"E3_6B_DinerPark_CHChloe_Look01_Triggered", "E3_6B_DinerPark_CHChloe_Look02_Triggered"},
            "Chloe's blue hair shows beneath her beanie outside the Two Whales."},
        {"LiSInteractionActor_CHTrucker_5", {"E3_6B_DinerPark_CHTrucker_Look01_Triggered"},
            "The trucker wears a camouflage cap and a red T-shirt that leaves his arm tattoo visible."},
        {"LiSInteractionActor_DeadBirds02_5", {"E3_6B_DinerPark_DeadBirds02_Look01_Triggered"},
            "The bird's speckled brown feathers and yellow breast show as it lies still on the ground."},
        {"LiSInteractionActor_DeadBirds_4", {"E3_6B_DinerPark_DeadBirds_Look01_Triggered"},
            "A small bird lies motionless on the ground outside the diner.",
            {"LiSInteractionActor_DeadBirds_6", "LiSInteractionActor_DeadBirds_7"}, {
                LiSInteractionActor_DeadBirds_4 = "A small tan and white bird lies motionless on the ground.",
                LiSInteractionActor_DeadBirds_6 = "Blue glints along the black and white feathers of the fallen bird.",
                LiSInteractionActor_DeadBirds_7 = "The bird on the ground has dark gray feathers edged with blue.",
            }},
        {"LiSInteractionActor_PetitionStand_2", {"E3_6B_DinerPark_PetitionStand_Look01_Triggered"},
            "A whale fills the blue and white flyers beneath the words \"SAVE OUR BAY.\""},
        {"LiSInteractionActor_RVDoor_0", {"E3_6B_DinerPark_RVDoor_Look01_Triggered"},
            "The narrow side door cuts through the horizontal stripes on Frank's RV."},
        {"LiSInteractionActor_RVWindow_1", {"E3_6B_DinerPark_RVWindow_Look01_Triggered"},
            "Dust coats the outside of the RV window."},
        {"LiSInteractionActor_AntSpiral_1", {"E3_6B_DinerPark_AntSpiral_Look01_Triggered"},
            "Ants form a dark spiral on the pavement around a dead bird."},
        {"LiSInteractionActor_CHHomeless_3", {"E3_6B_DinerPark_CHHomeless_Look01_Triggered"},
            "A gray-haired woman sits on the ground behind the diner beside a chain-link fence."},
        {"LiSInteractionActor_Truck_1", {"E3_6B_DinerPark_Truck_Look01_Triggered", "E3_6B_DinerPark_Truck_Look02_Triggered"},
            "A big rig stands across the road from the Two Whales."},
    },
    E3_6B_Diner_LD = {
        {"LiSInteractionActor_DinerDoor2_3", {},
            "One of the two entrance doors faces the parking lot outside the Two Whales."},
        {"LiSInteractionActor_DinerDoor_0", {},
            "The diner entrance opens beside the front row of red booths."},
        {"LiSInteractionActor_Graffiti02_22", {"E3_6B_Diner_Graffiti02_Look01_Triggered"},
            "Dark red handwriting reads \"The 7th Sign: The sea and sky will turn black and living things die because of it!!\""},
        {"LiSInteractionActor_Counterfood_11", {"E3_6B_Diner_Counterfood_Look01_Triggered"},
            "A curved glass display case lets customers see the food at the counter."},
        {"LiSInteractionActor_BeansPlate_8", {"E3_6B_Diner_BeansPlate_Look01_Triggered"},
            "Frank's plate of beans sits on the table between him and Max."},
        {"LiSInteractionActor_BeerPint_3", {"E3_6B_Diner_BeerPint_Look01_Triggered"},
            "A beer can stands on Frank's table beside his plate."},
        {"LiSInteractionActor_Graffiti01_0", {"E3_6B_Diner_Graffiti01_Look01_Triggered"},
            "Jagged blue letters read \"YOU KILLED KATE.\""},
        {"LiSInteractionActor_Graffiti10_1", {"E3_6B_Diner_Graffiti10_Look01_Triggered"},
            "Jagged blue letters read \"KATE SHOULD HAVE JUMPED.\""},
        {"LiSInteractionActor_Poster01_17", {"E3_6B_Diner_Poster01_Look01_Triggered"},
            "A black-and-white poster beside the restroom door shows school buildings with trees behind them."},
        {"LiSInteractionActor_TV_1", {"E3_6B_Diner_TV_Look01_Triggered"},
            "Two people sit facing each other on the diner TV. A city skyline fills the studio backdrop."},
        {"LiSInteractionActor_CHCop_16", {"E3_6B_Diner_CHCop_Look01_Triggered"},
            "A uniformed officer sits at the counter, his back to the booths."},
        {"LiSInteractionActor_CHNathan_3", {"E3_6B_Diner_CHNathan_Look01_Triggered", "E3_6B_Diner_CHNathan_Look02_Triggered"},
            "Nathan sits alone by the window in a red booth."},
        {"LiSInteractionActor_CHFrank_3", {"E3_6B_Diner_CHFrank_Look01_Triggered", "E3_6B_Diner_CHFrank_Look02_Triggered"},
            "Frank sits in a booth with his cap pulled low. A plate of beans sits in front of him."},
        {"LiSInteractionActor_Keys_9", {"E3_6B_Diner_Keys_Look01_Triggered"},
            "Frank's keys lie on the table by the diner window."},
        {"LiSInteractionActor_PostCardRack_14", {"E3_6B_Diner_PostCardRack_Look01_Triggered"},
            "Postcards overlap in wire pockets on a revolving rack."},
        {"LiSInteractionActor_Jukebox_10", {"E3_6B_Diner_Jukebox_Look01_Triggered"},
            "Rows of song titles fill the red jukebox."},
    },
    E3_6B_InsideRV_LD = {
        {"LiSInteractionActor_Object1_18", {"E3_6B_InsideRV_Object1_Look01_Triggered"},
            "A green box of plastic bags sits below the stereo. Orange lettering reads \"Easy Open\" and \"50\"."},
        {"LiSInteractionActor_Vent2_1", {"E3_6B_InsideRV_Vent2_Interact01_Triggered"},
            "A rectangular grille sits partway up the wall in the sleeping area."},
        {"LiSInteractionActor_Vent_3", {"E3_6B_InsideRV_Vent_Interact01_Triggered"},
            "A slotted metal grille sits just above floor level in the narrow aisle."},
        {"LiSInteractionActor_DrugRelatedItem_10", {"E3_6B_InsideRV_DrugRelatedItem_Look01_Triggered"},
            "A small blowtorch lies on the striped bedspread beside the nightstand."},
        {"LiSInteractionActor_Object9_17", {"E3_6B_InsideRV_Object9_Look01_Triggered"},
            "Green capsules have spilled from a prescription bottle beside the alarm clock."},
        -- Interact01 leads to the choice. Only ordinary Open should queue this caption.
        {"LiSInteractionActor_HighCupboardSalon01_7", {"E3_6B_InsideRV_HighCupboardSalon01_Interact02_Triggered"},
            "A row of wooden cupboards runs above the living area."},
        {"LiSInteractionActor_HighCupboardRoom02_5", {"E3_6B_InsideRV_HighCupboardRoom02_Interact01_Triggered"},
            "This is one of the overhead cupboards in the sleeping area."},
        {"LiSInteractionActor_HighCupboardRoom01_4", {"E3_6B_InsideRV_HighCupboardRoom01_Interact01_Triggered"},
            "A wooden cupboard hangs above the bed at the back of the RV."},
        {"LiSInteractionActor_HighCupboardKitchen01_9", {"E3_6B_InsideRV_HighCupboardKitchen01_Interact01_Triggered"},
            "A wooden cupboard hangs over the narrow kitchen counter."},
        {"LiSInteractionActor_Numbers_0", {"E3_6B_InsideRV_Numbers_Look01_Triggered"},
            "Handwritten tally marks run down the wall beside the names Martha, Mick, Katie, Bruce, Johnny and Tank."},
        {"LiSInteractionActor_Sink_3", {"E3_6B_InsideRV_Sink_Look01_Triggered"},
            "A metal drainboard extends from the sink beneath an open pizza box."},
        {"LiSInteractionActor_DirtyPlate_7", {"E3_6B_InsideRV_DirtyPlate_Look01_Triggered"},
            "Dirty plates, a glass and a bottle crowd the sink below the blinds."},
        {"LiSInteractionActor_BaseballBat_2", {"E3_6B_InsideRV_BaseballBat_Look01_Triggered"},
            "Dark blue tape wraps the grip of the pale wooden baseball bat."},
        {"LiSInteractionActor_BeerEmptyBottle_4", {"E3_6B_InsideRV_BeerEmptyBottle_Look01_Triggered"},
            "An empty glass beer bottle has been left in the cramped living space."},
        {"LiSInteractionActor_BrokenKnife_1", {"E3_6B_InsideRV_BrokenKnife_Look01_Triggered"},
            "The blade has snapped off short at the black handle."},
        {"LiSInteractionActor_CHChloe_6", {"E3_6B_InsideRV_CHChloe_Look01_Triggered"},
            "Chloe stands in the narrow aisle between the cupboards and the bed."},
        {"LiSInteractionActor_DogFood_21", {"E3_6B_InsideRV_DogFood_Look01_Triggered", "E3_6B_InsideRV_DogFood_Look02_Triggered"},
            "A bulky white and green sack holds Pompidou's food."},
        {"LiSInteractionActor_DogPlate_22", {"E3_6B_InsideRV_DogPlate_Look01_Triggered", "E3_6B_InsideRV_DogPlate_Look02_Triggered"},
            "A low, round dog bowl bears the name \"Pompidou.\""},
        {"LiSInteractionActor_Hifi01_1", {"E3_6B_InsideRV_Hifi_Look01_Triggered"},
            "Dark components and a speaker grille sit together in Frank's stereo setup."},
        {"LiSInteractionActor_Knife_4", {"E3_6B_InsideRV_Knife_Look01_Triggered", "E3_6B_InsideRV_Knife_Look02_Triggered"},
            "The kitchen knife has a metal blade and a black handle with rivets."},
        {"LiSInteractionActor_Object10_19", {"E3_6B_InsideRV_Object10_Look01_Triggered"},
            "Several candy bars are still in their wrappers."},
        {"LiSInteractionActor_Object4_9", {"E3_6B_InsideRV_Object4_Look01_Triggered"},
            "A frequency display and small controls fill the face of the dark police radio scanner."},
        {"LiSInteractionActor_PhotoDog_16", {"E3_6B_InsideRV_PhotoDog_Look01_Triggered", "E3_6B_InsideRV_PhotoDog_Look02_Triggered"},
            "In the framed snapshot Frank wears his cap. Pompidou presses in beside his face, tongue hanging out."},
        {"LiSInteractionActor_SteeringWheel_5", {"E3_6B_InsideRV_SteeringWheel_Look01_Triggered"},
            "The driver's seat faces the blinds over the windshield. The narrow living space extends behind it."},
    },
    E3_8A_LivingRoom_LD = {
        {"LiSInteractionActor_Object3_16", {"E3_8A_LivingRoom_Object3_Look01_Triggered"},
            "A DVD case lies on the floor beside the coffee table, between the couch and the television."},
        {"LiSInteractionActor_Snowball_3", {"E3_8A_LivingRoom_Snowball_Look01_Triggered", "E3_8A_LivingRoom_Snowball_Look02_Triggered"},
            "The snow globe on the brick mantel holds a tiny doe. Squirrel figurines flank the globe."},
        {"LiSInteractionActor_Book01_6", {},
            "Books with different colored spines fill the shelf behind the couch."},
        {"LiSInteractionActor_Cereales_0", {},
            "An open green cereal box with a cartoon figure on the front stands on the breakfast counter."},
        {"LiSInteractionActor_ChemineePot_8", {},
            "A round, wide-mouthed pot sits beside the brick fireplace."},
        {"LiSInteractionActor_Cookies_0", {},
            "A red packet marked \"Cookies\" lies near the television."},
        {"LiSInteractionActor_Graffiti_0", {},
            "A low brick hearth extends out from the fireplace beside the glass doors."},
        {"LiSInteractionActor_Holdall_1", {},
            "Loose coins and a matchbox lie together in a small dish on the kitchen counter."},
        {"LiSInteractionActor_PaperBin_10", {},
            "A small wastebasket sits on the floor at the end of the kitchen counter."},
        {"LiSInteractionActor_StashWindow_5", {},
            "The lower half of the window slides up beside the dining table."},
        {"LiSInteractionActor_WilliamCarKeys_0", {},
            "A cap rests on the coffee table in front of the floral couch."},
        {"LiSInteractionActor_WilliamHouseKeys_4", {"E3_8A_LivingRoom_WilliamHouseKeys_Look01_Triggered"},
            "Loose drawings and pens cover the dining table. A thick blue marker lies across one of the sketches."},
        {"LiSInteractionActor_GraffitiRevealed_1", {"E3_8A_LivingRoom_GraffitiRevealed_Look02_Triggered"},
            "A butterfly with spread wings is drawn in black outline."},
        {"LiSInteractionActor_Phone_2", {"E3_8A_LivingRoom_Phone_Look01_Triggered", "E3_8A_LivingRoom_Phone_Look02_Triggered"},
            "The handset rests on the home phone's cradle, within reach of the kitchen."},
        {"LiSInteractionActor_WilliamKitchen_2", {"E3_8A_LivingRoom_WilliamKitchen_Look01_Triggered"},
            "William wears an open checked shirt over a white T-shirt. He is making breakfast in the kitchen."},
        {"LiSInteractionActor_ChloeKitchen_3", {"E3_8A_LivingRoom_ChloeKitchen_Look01_Triggered"},
            "Young Chloe's hair is long and strawberry blond. She stands beside her dad at the stove."},
        {"LiSInteractionActor_Camera_1", {"E3_8A_LivingRoom_CAmera_Look01_Triggered"},
            "William's instant camera has a slot at the front for the developing photograph."},
    },
    E3_2A_Corridor_LD = {
        {"LiSInteractionActor_ArtDoor_5", {},
            "This door connects the locker-lined hall to Jefferson's photography classroom."},
        {"LiSInteractionActor_SciDoor01_2", {},
            "One of two doors into the lab, on the same side of the hall as the vending machine."},
        {"LiSInteractionActor_SciDoor02_4", {},
            "This entrance to the lab faces the photography classroom across the hall."},
        {"LiSInteractionActor_CHChloe_1", {},
            "Chloe wears a dark jacket and a beanie over her blue hair. A skull fills the front of her white shirt."},
        {"LiSInteractionActor_SodaCan1_0", {"E3_2A_Corridor_SodaCan1_Take02_Triggered"},
            "A diagonal blue stripe crosses the red soda can."},
        {"LiSInteractionActor_SodaCans_11", {"E3_2A_Corridor_SodaCan_Take02_Triggered"},
            "A red soda can with a blue stripe sits in the machine's delivery slot."},
        {"LiSInteractionActor_SodaMachine_4", {},
            "A poster on the red vending machine reads \"12 WAYS TO STAY HEALTHY\". A column of buttons runs down the right."},
        {"LiSInteractionActor_SugarPowder_4", {"E3_2A_Corridor_SugarPowder_Take02_Triggered"},
            "A picture of a cake sits below the blue words \"CASTER SUGAR\" on the white box."},
        {"LiSInteractionActor_TrashCan01_1", {"E3_2A_Corridor_TrashCan01_Interact01_Triggered"},
            "A dark bin with a flap marked \"PUSH\" stands at the end of the hall on the art classroom side."},
        {"LiSInteractionActor_TrashCan02_2", {"E3_2A_Corridor_TrashCan02_Interact01_Triggered"},
            "A dark bin with a flap marked \"PUSH\" stands at the end of the hall on the science lab side."},
        {"LiSInteractionActor_TrashCan03_3", {"E3_2A_Corridor_TrashCan03_Interact01_Triggered"},
            "A dark bin with a flap marked \"PUSH\" stands near the vending machine."},
        {"LiSInteractionActor_TrashCan04_4", {"E3_2A_Corridor_TrashCan04_Interact01_Triggered"},
            "A round opening tops the waste bin across the hall from the vending machine."},
        {"LiSInteractionActor_TrashCan05_5", {"E3_2A_Corridor_TrashCan05_Interact01_Triggered"},
            "A round opening tops the waste bin on the vending machine side of the hall."},
        {"LiSInteractionActor_TrashCan06_6", {"E3_2A_Corridor_TrashCan06_Interact01_Triggered"},
            "A round opening tops the waste bin against the science lab wall."},
        {"LiSInteractionActor_TrashCan07_7", {"E3_2A_Corridor_TrashCan07_Interact01_Triggered"},
            "A round opening tops the waste bin across from the science lab wall."},
        {"LiSInteractionActor_TrashCan08_8", {"E3_2A_Corridor_TrashCan08_Interact01_Triggered"},
            "A round opening tops the waste bin between the two lab doors."},
        {"LiSInteractionActor_TrashCan09_9", {"E3_2A_Corridor_TrashCan09_Interact01_Triggered"},
            "A round opening tops the waste bin across the hall from the lab."},
        {"LiSInteractionActor_TrophyCabinet_1", {"E3_2A_Corridor_TrophyCabinet_Look01_Triggered"},
            "Trophy cups and medals fill the glass case along the school hallway."},
        {"LiSInteractionActor_KateLocker_1", {"E3_2A_Corridor_KateLocker_Look01_Triggered", "E3_2A_Corridor_KateLocker_Look02_Triggered"},
            "Kate's narrow metal locker is one of a row of matching doors along the hallway."},
        {"LiSInteractionActor_LadiesRoomDoor_5", {"E3_2A_Corridor_LadiesRoomDoor_Look01_Triggered", "E3_2A_Corridor_LadiesRoomDoor_Look02_Triggered"},
            "The restroom door opens off the school hallway, beside the row of lockers."},
        {"LiSInteractionActor_LockDoor_1", {"E3_2A_Corridor_LockDoor_Look01_Triggered"},
            "The closed door separates the school office from the hallway."},
        {"LiSInteractionActor_Poster05_12", {"E3_2A_Corridor_Poster05_Look01_Triggered"},
            "The yellow poster reads \"Bully Free\" and \"It starts with me,\" with \"ME\" in large red letters."},
        {"LiSInteractionActor_Poster06_13", {"E3_2A_Corridor_Poster06_Look01_Triggered"},
            "A peace sign sits between the words \"No war\" and \"Peace & love.\""},
        {"LiSInteractionActor_VortexClub01_11", {"E3_2A_Corridor_VortexClub01_Look01_Triggered"},
            "A fiery cloud rises behind \"End of the World Party.\" The poster names Blackwell Swimming Pool and Thursday night, October 10, 2013."},
        {"LiSInteractionActor_VortexClub02_13", {"E3_2A_Corridor_VortexClub02_Look01_Triggered"},
            "A fiery cloud rises behind \"End of the World Party.\" The poster names Blackwell Swimming Pool and Thursday night, October 10, 2013."},
        {"LiSInteractionActor_VortexClub03_14", {"E3_2A_Corridor_VortexClub03_Look01_Triggered"},
            "The hanging banner advertises the End of the World Party at Blackwell Swimming Pool on Thursday night, October 10, 2013."},
        {"LiSInteractionActor_MPA01_2", {"E3_2A_Corridor_MPA01_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
        {"LiSInteractionActor_MPA02_3", {"E3_2A_Corridor_MPA02_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
        {"LiSInteractionActor_MPA03_4", {"E3_2A_Corridor_MPA03_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
        {"LiSInteractionActor_MPA04_6", {"E3_2A_Corridor_MPA04_Look01_Triggered"},
            "A missing-person flyer shows Rachel Amber in black and white. Her name and age, 19, appear below her portrait."},
    },
    E3_1A_Bathroom_LD = {
        {"LiSInteractionActor_Shower_41", {"E3_1A_Bathroom_Shower_Interact01_Triggered"},
            "A round metal showerhead projects from the wall inside the stall."},
        {"LiSInteractionActor_CHTaylor_3", {"E3_1A_Bathroom_CHTaylor_Look01_Triggered", "E3_1A_Bathroom_CHTaylor_Look02_Triggered"},
            "Taylor stands over a bathroom sink with one hand raised to her face. Her long blonde hair hangs over her jacket, and she wears pale shorts."},
    },
    E3_1A_DanaRoom_LD = {
        {"LiSInteractionActor_CHDana_0", {"E3_1A_DanaRoom_CHDana_Look01_Triggered", "E3_1A_DanaRoom_CHDana_Look02_Triggered"},
            "Dana wears her dark hair in a high ponytail. Long triangular earrings hang beside her face."},
        {"LiSInteractionActor_ClubSticker01_1", {"E3_1A_DanaRoom_ClubSticker01_Look01_Triggered"},
            "A black-and-white sticker on Dana's dresser reads \"The Vortex Club.\" Below the spiral logo are the words \"Coming Soon.\""},
        {"LiSInteractionActor_DanaLaptop_33", {"E3_1A_DanaRoom_DanaLaptop_Look01_Triggered"},
            "Dana's laptop sits open, its screen above a dark keyboard."},
        {"LiSInteractionActor_HalloweenStuff_1", {"E3_1A_DanaRoom_HalloweenStuff_Look01_Triggered"},
            "An open cardboard box holds two white skulls, an orange mask and a fluffy white garland."},
    },
    E3_1A_VicRoom_LD = {
        {"LiSInteractionActor_Object01_12", {},
            "A little figure glows green on Victoria's shelf."},
        {"LiSInteractionActor_Drawer2_4", {"E3_1A_VicRoom_Drawer2_Interact01_Triggered"},
            "A round white knob stands out against the wood of Victoria's dresser drawer."},
        {"LiSInteractionActor_ClubSticker02_1", {"E3_1A_VicRoom_ClubSticker02_Look01_Triggered"},
            "A figure falls headfirst into a spiral under the words \"Enter the Vortex Club.\""},
        {"LiSInteractionActor_Cookies_37", {"E3_1A_VicRoom_Cookies_Look01_Triggered"},
            "Two cookies are pictured on the red and white box marked \"Chocolate Cookies.\""},
        {"LiSInteractionActor_Object02_14", {"E3_1A_VicRoom_Object02_Look01_Triggered"},
            "Fashion magazines overlap. \"International Model\" and \"Hollywood girls\" share one cover. Another reads \"HOT HOT PANTS.\""},
        {"LiSInteractionActor_Poster06_3", {"E3_1A_VicRoom_Poster06_Look01_Triggered"},
            "Factory smoke fills the black-and-white poster for \"NEW VISIONS '03,\" the Seattle Arts Expo at the Chase Space."},
        {"LiSInteractionActor_VictoriaLaptop_0", {"E3_1A_VicRoom_VictoriaLaptop_Look01_Triggered"},
            "Victoria's laptop stands open on the desk below her windows."},
        {"LiSInteractionActor_VictoriaShoes_18", {"E3_1A_VicRoom_VictoriaShoes_Look01_Triggered"},
            "Red and black high heels stand together in Victoria's room."},
    },
    E3_2A_ArtClass_LD = {
        {"LiSInteractionActor_StrongScotchTape1_2", {"E3_2A_ArtClass_StrongScotchTape1_Take01_Triggered"},
            "A thick roll of gray tape sits on a high surface at the back of the classroom."},
        {"LiSInteractionActor_StrongScotchTape_1", {"E3_2A_ArtClass_StrongScotchTape_Take01_Triggered"},
            "A wide roll of gray tape with a pale cardboard core sits below desk height."},
        {"LiSInteractionActor_PackOfCigarettes_8", {"E3_2A_ArtClass_PackOfCigarettes_Look01_Triggered"},
            "A small white cigarette pack lies flat on the dark tabletop."},
        {"LiSInteractionActor_ArcadiaPicture02_7", {"E3_2A_ArtClass_ArcadiaPicture02_Look01_Triggered"},
            "A lighthouse rises above trees on a dark cliff in the photograph."},
        {"LiSInteractionActor_GroupPhoto_1", {"E3_2A_ArtClass_GroupPhoto_Look01_Triggered"},
            "Eight students pose at classroom tables. Five sit in front with three behind them."},
        {"LiSInteractionActor_Poster01_5", {"E3_2A_ArtClass_Poster01_Look01_Triggered", "E3_2A_ArtClass_Poster01_Look02_Triggered"},
            "The Everyday Heroes photo contest poster shows a figure standing hands on hips above a city skyline."},
    },
    E3_5A_Corridor_LD = {
        {"LiSInteractionActor_ArcadiaBayPoster_16", {"E3_5A_Corridor_ArcadiaBayPoster_Look01_Triggered"},
            "An aerial photograph shows the town curving around the water, with wooded hills beyond. Spaced white letters below read \"ARCADIA BAY\"."},
        {"LiSInteractionActor_Window_14", {"E3_5A_Corridor_Window_Look01_Triggered"},
            "Daylight comes through the upstairs hall window, overlooking the neighboring houses."},
        {"LiSInteractionActor_ParentsRoomDoor_3", {"E3_5A_Corridor_ParentsRoomDoor_Look01_Triggered"},
            "A closed wooden door on the upstairs landing leads to Joyce and David's room."},
    },
    E3_5B_Garage_LD = {
        {"LiSInteractionActor_BackDoor_0", {},
            "The door is at the far end of the hall, beyond the entrance to the garage."},
        {"LiSInteractionActor_CupBoard01_5", {},
            "A wall cupboard hangs over the padlock on the workbench."},
        {"LiSInteractionActor_CupBoard02_1", {"E3_5B_Garage_CupBoard02_Interact01_Triggered", "E3_5B_Garage_CupBoard02_Interact02_Triggered"},
            "A cupboard hangs directly above David's laptop."},
        {"LiSInteractionActor_GunRack_7", {},
            "A small light hangs over the tall cabinet beside the workbench."},
        {"LiSInteractionActor_Car_4", {"E3_5B_Garage_Car_Look01_Triggered"},
            "A dark roof curves down to the pale trunk of the car parked in the garage."},
        {"LiSInteractionActor_Laptop_4", {"E3_5B_Garage_Laptop_Look01_Triggered", "E3_5B_Garage_Laptop_Look02_Triggered", "E3_5B_Garage_Laptop_Look03_Triggered"},
            "David's open laptop sits on the workbench with cabinets and drawers around it."},
        {"LiSInteractionActor_WeaponClosetLocker_1", {"E3_5B_Garage_WeaponClosetLock_Look01_Triggered", "E3_5B_Garage_WeaponClosetLock_Look02_Triggered"},
            "Four numbered wheels sit in the brass body of the padlock on the gun cabinet."},
    },
    E3_5B_LivingRoom_LD = {
        {"LiSInteractionActor_BayWindow_87", {},
            "Sliding glass doors look out from the dining area onto the fenced lawn."},
        {"LiSInteractionActor_Window_3", {},
            "A sash window overlooks the backyard beside the dining table."},
        {"LiSInteractionActor_GarageDoor_3", {},
            "This interior door leads from the kitchen area into the garage."},
        {"LiSInteractionActor_CHChloe_3", {},
            "Chloe's bright blue hair falls across one eye. She wears a white tank top."},
        {"LiSInteractionActor_CHDavid_1", {},
            "David wears a dark uniform and a cap marked \"SECURITY\"."},
        {"LiSInteractionActor_Eggs_6", {"E3_5B_LivingRoom_Eggs_Take01_Triggered"},
            "A red stamp on the pale carton reads \"EGGS\" and \"6 LARGE\"."},
        {"LiSInteractionActor_Milk_13", {"E3_5B_LivingRoom_Milk_Take01_Triggered"},
            "A blue band circles the bottle above a label reading \"Milk\" and \"LOW FAT\"."},
        {"LiSInteractionActor_Seat_8", {},
            "A wooden chair is pulled up to the breakfast table beside the window."},
        {"LiSInteractionActor_BeerBottle_3", {"E3_5B_LivingRoom_BeerBottle_Look01_Triggered"},
            "A dark glass beer bottle bears a \"Beer Fresh\" label."},
        {"LiSInteractionActor_Bird_1", {"E3_5B_LivingRoom_Bird_Look01_Triggered"},
            "The little blue bird is inside the house, on the living-room side of the kitchen."},
        {"LiSInteractionActor_Cereal_2", {"E3_5B_LivingRoom_Cereal_Look01_Triggered"},
            "A long-nosed cartoon character and a bowl of cereal fill the front of the bright box."},
        {"LiSInteractionActor_CHJoyce_2", {"E3_5B_LivingRoom_CHJoyce_Look01_Triggered"},
            "Joyce stands at the kitchen stove in her street clothes, her blonde hair swept back."},
        {"LiSInteractionActor_DeadPlant_1", {"E3_5B_LivingRoom_DeadPlant_Look01_Triggered"},
            "Dry stems hang over the rim of the vase."},
        {"LiSInteractionActor_Fridge_0", {"E3_5B_LivingRoom_Fridge_Look01_Triggered"},
            "The pale refrigerator has a recessed dispenser set into the front door."},
        {"LiSInteractionActor_PeanutButter_4", {"E3_5B_LivingRoom_PeanutButter_Look01_Triggered"},
            "A squirrel decorates the label on a jar of peanut butter with a blue lid."},
        {"LiSInteractionActor_Phone_3", {"E3_5B_LivingRoom_Phone_Look01_Triggered"},
            "The handset rests in the base beside the answering machine controls."},
    },
}

function M.register(register)
    local room = "E3_1A_Corridor_LD"
    local function slate(actor, fact, alive, dead)
        register(room, actor, {
            facts = {fact},
            description = function(read)
                if read("E2_4C_KateIsAlive") == true then return alive end
                if read("E2_4C_KateIsDead") == true then return dead end
            end,
        })
    end
    slate("LiSInteractionActor_BrookeSlate_15", "E3_1A_Corridor_BrookeSlate_Look01_Triggered",
        [[Brooke's board reads "WE'LL WAIT FOR KATE!" with Kate's name in orange.]],
        [[Brooke's board reads "AVENGE KATE MARSH" with "AVENGE" in orange.]])
    slate("LiSInteractionActor_DanaSlate_17", "E3_1A_Corridor_DanaSlate_Look01_Triggered",
        [[In pink on Dana's board, "WAITING FOR YOU KATE". A wavy line surrounds Kate's name.]],
        [[In pink on Dana's board, "I MISS YOUR LIGHT KATE" above a cross.]])
    slate("LiSInteractionActor_JulietSlate_23", "E3_1A_Corridor_JulietSlate_Look01_Triggered",
        [[Under Juliet's name and a smiley face, "Waiting for you Kate.." Below in black, "NO MONEY NO HONEY BUT STILL FUNNY"]],
        [[Under Juliet's name and a smiley face, "Never Forget Kate!" Below in black, "Y U NO PICK UP MY CALLS?"]])
    slate("LiSInteractionActor_StellaSlate_19", "E3_1A_Corridor_StellaSlate_Look01_Triggered",
        [[Stella has circled the words "Kate, I just want you to know you're in our thoughts".]],
        [[Under Stella's name, "MISS YOU KATE" above a crying face.]])
    register(room, "LiSInteractionActor_KateDoor_35", {
        facts = {"E3_1A_Corridor_KateDoor_Look01_Triggered", "E3_1A_Corridor_KateDoor_Look02_Triggered"},
        description = function(read)
            if read("E2_4C_KateIsDead") == true then
                return "Yellow barricade tape crosses Kate's door above a portrait and candles."
            end
            if read("E2_4C_KateIsAlive") == true then
                return "Yellow tape stretches across Kate's door. It reads POLICE LINE DO NOT CROSS."
            end
        end,
    })
    register(room, "LiSInteractionActor_KateSlate_25", {
        facts = {"E3_1A_Corridor_KateSlate_Look01_Triggered"},
        description = function(read)
            if read("E2_4C_KateIsDead") == true then
                return [[Across Kate's slate, classmates have written "I'm sorry Kate", "We love you!" and "RIP" in different colors.]]
            end
        end,
    })
    register("E3_1A_Corridor_LD", "LiSInteractionActor_MaxSlate_11", {
        facts = {"E3_1A_Corridor_MaxSlate_Look01_Triggered", "E3_1A_Corridor_MaxSlate_Look02_Triggered"},
        description = function(read)
            if read("E2_4C_KateIsAlive") == true then
                return "Max's green board reads \"Tyger! tyger! burning bright, in the forest of the night; What immortal hand or eye, could frame thy fearful symmetry?\" Beneath it, \"Blake, for Kate Marsh\" and a heart."
            end
            if read("E2_4C_KateIsDead") == true then
                return "Max's green board reads \"Are we fallen angels who didn't want to believe that nothing is nothing?\" Beneath it, \"Kerouac, in memory of Kate Marsh.\""
            end
        end,
    })
    register("E3_1A_Corridor_LD", "LiSInteractionActor_TaylorSlate_21", {
        facts = {"E3_1A_Corridor_TaylorSlate_Look01_Triggered", "E3_1A_Corridor_TaylorSlate_Look02_Triggered"},
        description = function(read)
            if read("E2_4C_KateIsAlive") == true then
                return "In pink on Taylor's slate, \"Praying for a fast recovery Kate\" above a heart."
            end
            if read("E2_4C_KateIsDead") == true then
                return "In pink on Taylor's slate, \"My prayers for you Kate\" above a heart."
            end
        end,
    })
    register("E3_1A_MaxRoom_LD", "LiSInteractionActor_Plant_1", {
        facts = {"E3_1A_MaxRoom_plant_Look01_Triggered", "E3_1A_MaxRoom_plant_Look02_Triggered", "E3_1A_MaxRoom_plant_Look03_Triggered", "E3_1A_MaxRoom_plant_Look04_Triggered", "E3_1A_MaxRoom_plant_Look05_Triggered", "E3_1A_MaxRoom_plant_Look06_Triggered"},
        description = function(read)
            if read("LISA_PlantIsDead") == true then
                return "The plant droops over the rim of the pot marked \"Lisa.\""
            end
            if read("LISA_PlantIsAlive") == true then
                return "Lisa stands upright in a blue pot with her name on the side."
            end
        end,
    })
    register("E3_1B_CampusB_LD", "LiSInteractionActor_BrokenWindow_1", {
        facts = {"E3_1B_CampusB_BrokenWindow_Look01_Triggered", "E3_1B_CampusB_BrokenWindow_Look02_Triggered"},
        description = function(read)
            if read("E1_3B_MIN_SaveAlyssa") == true then
                return "Cardboard covers the lower windowpane."
            end
            if read("E1_3B_MIN_SaveAlyssa") == false then
                return "The glass in the dorm window is intact."
            end
        end,
    })
    register("E3_3A_SwimPool_LD", "LiSInteractionActor_CHChloe_0", {
        facts = {"E3_3A_SwimPool_CHChloe_Look01_Triggered", "E3_3A_SwimPool_CHChloe_Look02_Triggered", "E3_3A_SwimPool_CHChloe_Look03_Triggered"},
        description = function(read)
            if read("CanLeaveWithChloe") == true then
                return "Chloe waits for Max beside the lockers."
            end
            local hiding = read("E3_3A_SwimPool_LD_StealthOn")
            if hiding == true then
                return "Chloe crouches out of sight in the locker room."
            end
            if hiding ~= false then return end
            if read("E3_3A_SwimPool_LD_ChloeIsInThePool") == true then
                return "Chloe swims in the illuminated pool."
            end
            local side_chosen = read("SwimPool_SideChosen")
            if side_chosen == false then
                return "Chloe waits in the entrance hall by the locker rooms."
            end
            if side_chosen == true and read("E3_3A_PoolsLightsON") == false then
                return "Chloe waits by the pool in the dark."
            end
        end,
    })
    register("E3_5B_LivingRoom_LD", "LiSInteractionActor_Plate_1", {
        facts = {"E3_5B_LivingRoom_Plate_Look01_Triggered", "E3_5B_LivingRoom_Plate_Look02_Triggered"},
        description = function(read)
            if read("E3_5B_LivingRoom_LD_BreakfastPancakes") == true then
                return "A stack of pancakes fills Max's breakfast plate."
            end
            if read("E3_5B_LivingRoom_LD_BreakfastEggs") == true then
                return "Joyce has laid strips of bacon alongside the eggs on Max's plate."
            end
        end,
    })
    register("E3_1A_Bathroom_LD", "LiSInteractionActor_Mirror2_2", {
        facts = {"E3_1A_Bathroom_Mirror2_Look01_Triggered"},
        description = function(read)
            if read("E2_1A_MIN_EraseKateLink") == false and read("E2_4C_KateIsDead") == true then
                return [[Around a red lipstick smear, messages read "Fuck the HATERS," "sorry Kate" and "KATE MARSH DIED FOR OUR SINS."]]
            end
            return "A broad smear of red lipstick crosses the bathroom mirror."
        end,
    })
    local kitchen = "E3_8A_LivingRoom_LD"
    for _, action in ipairs({
        {"LiSInteractionActor_StashCoach_0", "E3_8A_LivingRoom_StashCoach_Interact01_Triggered",
            "Max slips the car keys into the couch.",
            "A floral couch faces the television across a low coffee table."},
        {"LiSInteractionActor_StashFlowerPot_0", "E3_8A_LivingRoom_StashFlowerPot_Interact01_Triggered",
            "Max hides the keys in the flowerpot.",
            "A potted plant stands near the sliding glass doors."},
        {"LiSInteractionActor_StashVase_0", "E3_8A_LivingRoom_StashVase_Interact01_Triggered",
            "Max drops the keys into the vase.",
            "A narrow vase holds flowers beside the telephone in the hall."},
        {"LiSInteractionActor_StashSink_7", "E3_8A_LivingRoom_StashSink_Interact01_Triggered",
            "Max drops the keys into the water in the kitchen sink.",
            "The sink is set into the counter along the kitchen wall."},
        {"LiSInteractionActor_StashOutsideDoor_10", "E3_8A_LivingRoom_StashOutsideDoor_Interact01_Triggered",
            "Max throws the keys out through the patio door.",
            "Tall sliding glass doors lead out to the backyard."},
    }) do
        local actor, fact, line, before = table.unpack(action)
        register(kitchen, actor, {
            facts = {fact},
            description = function(read)
                local done = read(fact)
                if done == true then return line end
                if done == false then return before end
            end,
        })
    end
    local unplug = "E3_8A_LivingRoom_PhonePlug_Interact01_Triggered"
    register(kitchen, "LiSInteractionActor_PhonePlug_1", {
        facts = {"E3_8A_LivingRoom_PhonePlug_Look01_Triggered", unplug},
        description = function(read)
            local pulled = read(unplug)
            if pulled == true then return "Max pulls the phone cord from the wall." end
            if pulled == false then return "The phone cord runs to a socket in the wall." end
        end,
    })
    register("E3_3A_SwimPool_LD", "LiSInteractionActor_GuestList_1", {
        facts = {"E3_3A_SwimPool_GuestList_Look01_Triggered", "E3_3A_SwimPool_GuestList_Interact01_Triggered", "E3_3A_SwimPool_GuestList_Interact02_Triggered"},
        description = function(read)
            if read("E3_3A_SwimPool_GuestList_Interact02_Triggered") == true then return "Max crosses names off the party guest list." end
            if read("E3_3A_SwimPool_GuestList_Interact01_Triggered") == true then return "Max writes her name on the party guest list." end
            return "A clipboard by the pool holds the Vortex Club party guest list."
        end,
    })
end

return M
