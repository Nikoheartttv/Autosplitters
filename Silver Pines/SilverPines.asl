state("Carpenter") {}

startup
{
    Assembly.Load(File.ReadAllBytes("Components/uhara10")).CreateInstance("Main");
    vars.Uhara.AlertGameTime();

    vars.CompletedSplits = new HashSet<string>();
    vars.PendingSplits = new List<string>();
    vars.ItemNames = new List<string>();
    vars.ItemCounts = new List<int>();
    vars.PrevStashEntries = new List<IntPtr>();
    vars.SeenPrev = new HashSet<IntPtr>();
    vars.SeenNow = new HashSet<IntPtr>();
    vars.EddieSceneSeen = false;
    vars.BossSeen = new HashSet<string>();
    vars.TotalTime = 0.0f;
    vars.LastPlaytime = 0.0f;

    vars.BossScenes = new Dictionary<string, string>
    {
        { "Sheriff_Lobby", "Boss_Sheriff" },
        { "Apartment_Boss", "Boss_Apartment" },
        { "Nightmare_Church_Chapel", "Boss_Church" },
        { "Park_Townhall_Assembly_Hall", "Boss_Pursuer" },
        { "Downtown_Market_St_Alley_Sewer", "Boss_Fogshambler" },
        { "Studio_Stage", "Boss_Pursuer2" },
        { "Nightmare_Studio_Logic", "Boss_Madam" },
        { "Downtown_Nightmare_Boss_Meatball", "Boss_Server" }
    };

    dynamic[,] _settings =
    {
        { "AutoReset", false, "Auto Reset when entering Main Menu", null },
        { "Splits", true, "Splits", null },
            { "Area_Outskirts", true, "Silver Pines Outskirts", "Splits" },
                { "Key_Outskirts_Checkin", true, "Crimson Bear Motel Check-in Key", "Area_Outskirts" },
                { "Misc_Fuses_40A_1", true, "Electrical Fuse (40A) 1", "Area_Outskirts" },
                { "Key_Motel_Alley", false, "Poolside Key", "Area_Outskirts" },
                { "Key_Card_Grizzly_Suite", true, "Grizzly Suite Keycard", "Area_Outskirts" },
                { "Misc_Motel_Door_Knob_Grime", true, "Grime Covered Object (Doorknob)", "Area_Outskirts" },
                { "RabbitHoleCutscene", true, "Rabbit Hole Cutscene", "Area_Outskirts" },
                { "Boss_Mantis", true, "Defeat Tunnel Boss", "Area_Outskirts" },
                { "Key_Motel_Card_Red_Lady", true, "Motel Room 3 Keycard", "Area_Outskirts" },
                { "Grp_Outskirts_Memento", true, "Mementos", "Area_Outskirts" },
                    { "Artifact_DamageReduction_Iron_Ball", true, "Corroded Iron Ball", "Grp_Outskirts_Memento" },
                    { "Artifact_FasterMelee_Switchblade_Cufflink", true, "Switchblade Cufflink", "Grp_Outskirts_Memento" },
                    { "Artifact_FasterStaminaRecovery_Bear", true, "Chipped Ceramic Bear", "Grp_Outskirts_Memento" },
                    { "Artifact_FasterReloads_Matchstick_Box", true, "Empty Matchstick Box", "Grp_Outskirts_Memento" },
                { "Grp_Outskirts_Star", true, "Stars", "Area_Outskirts" },
                    { "Star_MotelRoom3", true, "Star - Crimson Bear Motel Room 3", "Grp_Outskirts_Star" },
            { "Area_Downtown", true, "Downtown", "Splits" },
                { "Key_Downtown_Alley", true, "Riverside Bridge Key", "Area_Downtown" },
                { "Misc_Fuses_20A", true, "Electrical Fuse (20A)", "Area_Downtown" },
                { "Misc_Ring_Alice", true, "Gold Ring (Alice's)", "Area_Downtown" },
                { "Grp_Downtown_Memento", true, "Mementos", "Area_Downtown" },
                    { "Artifact_IncreasedMeleeDamageDurabilityLoss_Tooth", true, "Mended Tooth", "Grp_Downtown_Memento" },
                    { "Artifact_BetterHeadshot_Smooth_Stone", true, "Smooth Stone With A Hole", "Grp_Downtown_Memento" },
                    { "Artifact_FasterHealing_Polaroid", true, "Repaired Polaroid", "Grp_Downtown_Memento" },
                    { "Artifact_BetterRunningAttack_Ram_Buckle", true, "Worn Silver Buckle", "Grp_Downtown_Memento" },
                    { "Artifact_IncreasedChargeAttack_Smooth_Coin", true, "Faceless Coin", "Grp_Downtown_Memento" },
                { "Grp_Downtown_Star", true, "Stars", "Area_Downtown" },
                    { "Star_RabbitHole", true, "Star - The Rabbit Hole", "Grp_Downtown_Star" },
                    { "Star_DiggerHole", true, "Star - Digging Man's Hole", "Grp_Downtown_Star" },
                    { "Grp_Apartments", true, "Union Apartments", "Area_Downtown" },
                    { "Misc_Apartment_Stairwell_Key", false, "Union Level 3 Key", "Grp_Apartments" },
                    { "misc_terpentine", false, "Paint Solvent", "Grp_Apartments" },
                    { "Misc_Elevator_Button", true, "Elevator 4A Button", "Grp_Apartments" },
                    { "Key_Apartment_4B", true, "Apartment 4B Key", "Grp_Apartments" },
                    { "Boss_Apartment", true, "Defeat the Union Apartment Boss", "Grp_Apartments" },
                    { "Misc_Station_Bell_D", true, "Cable Station Bell (D) - Union Apartments", "Grp_Apartments" },
                    { "Grp_Apartments_Memento", true, "Mementos", "Grp_Apartments" },
                        { "Artifact_Swimming_Glass_Shard", true, "Sea Polished Glass Shard", "Grp_Apartments_Memento" },
                        { "Artifact_IncreasedMeleeDamageCombo_V_Pick", true, "V Guitar Pick", "Grp_Apartments_Memento" },
                { "Grp_TownSquare", true, "Town Square", "Area_Downtown" },
                    { "Misc_Park_Tong", true, "Fireplace Tongs", "Grp_TownSquare" },
                    { "Key_Park_Townhall_Office", false, "Townhall Office Key", "Grp_TownSquare" },
                    { "Misc_Park_Mold", true, "Mask Mold", "Grp_TownSquare" },
                    { "Misc_Park_Mask2", true, "Blissful Mask", "Grp_TownSquare" },
                    { "Misc_Plaster", false, "Unmixed Clay", "Grp_TownSquare" },
                    { "Misc_Manhole_Cover_Key", true, "Manhole Cover Key", "Grp_TownSquare" },
                    { "Misc_Park_Mask1", true, "Weeping Mask", "Grp_TownSquare" },
                    { "Misc_Park_Mask4", true, "Malformed Mask", "Grp_TownSquare" },
                    { "Boss_Pursuer", true, "Defeat the Town Hall Boss", "Grp_TownSquare" },
                    { "Misc_Station_Bell_F", true, "Cable Station Bell (F) - Town Hall", "Grp_TownSquare" },
                    { "Grp_TownSquare_Memento", true, "Mementos", "Grp_TownSquare" },
                        { "Artifact_ReducedMeleeStaminaCost_Sober_Chip", true, "30 Days Sober", "Grp_TownSquare_Memento" },
                        { "Artifact_IncreasedMeleeDamageLowHP_Broken_Watch", true, "Cracked Wrist Watch", "Grp_TownSquare_Memento" },
                { "Grp_Sewers", true, "Sewers", "Area_Downtown" },
                    { "Misc_Cog_Medium", true, "Heavy Mechanical Cog", "Grp_Sewers" },
                    { "Sewer_Flow_A", true, "Sluice Gate Flow A", "Grp_Sewers" },
                    { "Sewer_Flow_B", true, "Sluice Gate Flow B", "Grp_Sewers" },
                    { "Sewer_Flow_C", true, "Sluice Gate Flow C", "Grp_Sewers" },
                    { "Boss_Fogshambler", true, "Defeat the Sewers Boss", "Grp_Sewers" },
                    { "Misc_Station_Bell_E", true, "Cable Station Bell (E) - Sewers", "Grp_Sewers" },
                    { "Grp_Sewers_Memento", true, "Mementos", "Grp_Sewers" },
                        { "Artifact_IncreasedRangedDamageHigherRecoil_Spur", true, "Rusted Spur", "Grp_Sewers_Memento" },
                        { "Artifact_EnableDodgeRoll_Cat_Collar", true, "Cat Collar", "Grp_Sewers_Memento" },
                        { "Artifact_IncreasedSlashingDamage_Driftwood_Stake", true, "Driftwood Stake", "Grp_Sewers_Memento" },
            { "Area_Riverside", true, "Riverside", "Splits" },
                { "Key_Riverside_Path", false, "Riverside Junkyard Gate Key", "Area_Riverside" },
                { "Tool_Flashlight", true, "Flashlight", "Area_Riverside" },
                { "Melee_Crowbar", true, "Crowbar", "Area_Riverside" },
                { "Boss_Sheriff", true, "Defeat Deputy Roberts", "Area_Riverside" },
                { "Misc_Station_Bell_A", true, "Cable Station Bell (A) - Sheriff Station", "Area_Riverside" },
                { "Grp_Riverside_Memento", true, "Mementos", "Area_Riverside" },
                    { "Artifact_RateOfFire_Snake_Earring", true, "Snake Earring", "Grp_Riverside_Memento" },
                    { "Artifact_ReducedDodgingStaminaCost_Hula", true, "Hula Figurine", "Grp_Riverside_Memento" },
                    { "Artifact_LastShotMagazineBonusDamage_Badge", true, "Badge 0013", "Grp_Riverside_Memento" },
            { "Area_ChurchHill", true, "Church Hill", "Splits" },
                { "Key_Church_Flower", true, "Flower Shop Key", "Area_ChurchHill" },
                { "Key_Church_Hill_Crematorium", true, "Funeral Home Key", "Area_ChurchHill" },
                { "Key_Church_Cemetary", false, "Cemetery Key", "Area_ChurchHill" },
                { "Misc_Parish_Cube_1", true, "Metal Cube 1", "Area_ChurchHill" },
                { "Melee_Sledgehammer", true, "Sledgehammer", "Area_ChurchHill" },
                { "Misc_Church_Lever", true, "Crank Handle", "Area_ChurchHill" },
                { "Misc_Parish_Cube_2", true, "Metal Cube 2", "Area_ChurchHill" },
                { "Misc_Parish_Cube_3", true, "Metal Cube 3", "Area_ChurchHill" },
                { "Boss_Church", true, "Defeat the Church Boss", "Area_ChurchHill" },
                { "Misc_Station_Bell_B", true, "Cable Station Bell (B) - Church Hill", "Area_ChurchHill" },
                { "Grp_ChurchHill_Memento", true, "Mementos", "Area_ChurchHill" },
                    { "Artifact_FasterSprint_Compass", true, "Damaged Compass Memento", "Grp_ChurchHill_Memento" },
                    { "Artifact_IncreasedRangedDmgMoreDmgTaken_Dice", true, "Dice Pair", "Grp_ChurchHill_Memento" },
                    // Either/or memento: the bird you feed decides which corsage drops.
                    { "Artifact_BetterWeaponHandling_Corsage_Flower", true, "Old Corsage", "Grp_ChurchHill_Memento" },
                    { "Artifact_MoreDamage_Corsage_Bloody", true, "Bloody Corsage", "Grp_ChurchHill_Memento" },
                { "Grp_ChurchHill_Star", true, "Stars", "Area_ChurchHill" },
                    { "Star_ChurchCowboy", true, "Star - Cowboy, Quiet Hour", "Grp_ChurchHill_Star" },
            { "Area_Mountain", true, "Mt. Siah Kopa", "Splits" },
                { "CableCar_Mountain", true, "Cable Car Arrived On Mountain", "Area_Mountain" },
                { "Misc_Fuses_40A_2", true, "Electrical Fuse (40A) 2", "Area_Mountain" },
                { "Misc_Fuses_40A_3", true, "Electrical Fuse (40A) 3", "Area_Mountain" },
                { "Grp_Thelend", true, "Thelend Broadcasting", "Area_Mountain" },
                    { "Key_Studio_Backdoor", true, "Backdoor Key", "Grp_Thelend" },
                    { "Misc_Studio_Lens_Cyan", true, "Cyan Lens", "Grp_Thelend" },
                    { "Key_Studio_Staff", false, "Stage 1 Key", "Grp_Thelend" },
                    { "Misc_Studio_Lens_Magenta", true, "Magenta Lens", "Grp_Thelend" },
                    { "Key_Studio_Tower", true, "Tower Key", "Grp_Thelend" },
                    { "Misc_Studio_Lens_Yellow", true, "Yellow Lens", "Grp_Thelend" },
                    { "Boss_Pursuer2", true, "Defeat the Thelend Broadcasting Boss", "Grp_Thelend" },
                    { "Grp_Thelend_Memento", true, "Mementos", "Grp_Thelend" },
                        { "Artifact_IncreasedHealthDmgStamina_8_Ball", true, "8 Ball Gear Shift", "Grp_Thelend_Memento" },
                        { "Artifact_FasterMeleeCharge_Glove", true, "Red Driving Glove", "Grp_Thelend_Memento" },
                    { "Grp_Thelend_Star", true, "Stars", "Grp_Thelend" },
                        { "Star_ThelendNPC", true, "Star - Thelend Broadcasting Lot NPC", "Grp_Thelend_Star" },
            { "Area_Between", true, "A Place Between", "Splits" },
                { "Grp_Between", true, "Nightmare Studio", "Area_Between" },
                    { "Misc_Studio_Red_Tape", true, "Cassette Tape", "Grp_Between" },
                    { "Misc_Nightmare_Studio_Spike_1", true, "Spike 1", "Grp_Between" },
                    { "Misc_Wire_Cutter", true, "Wire Cutter", "Grp_Between" },
                    { "Misc_Nightmare_Studio_Spike_2", true, "Spike 2", "Grp_Between" },
                    { "Misc_Studio_Dial", true, "Rotary Dial", "Grp_Between" },
                    { "Misc_Nightmare_Studio_Spike_3", true, "Spike 3", "Grp_Between" },
                    { "Boss_Madam", true, "Defeat Strange Tree Boss", "Grp_Between" },
                    { "Grp_Between_Memento", true, "Mementos", "Grp_Between" },
                        { "Artifact_RangedPenetration_Polaroid_Negative", true, "Polaroid Negative", "Grp_Between_Memento" },
            { "Ring_Box_Opened", true, "Eddie's Ring (ring box, all 5 stars)", "Splits" },
            { "EndingsSplits", true, "Endings", "Splits" },
                { "Choice_Shoot", true, "Kill or Leave Eddie Velvet", "EndingsSplits" },
                    { "Shoot_Eddie", true, "Kill Eddie", "Choice_Shoot" },
                    { "Leave_Eddie", true, "Leave Eddie", "Choice_Shoot" },
                { "Ending_Leave", true, "ENDING - Leave", "EndingsSplits" },
                { "Ending_Live", true, "ENDING - Live", "EndingsSplits" },
                { "Choice_Rest", true, "'Rest' Ending", "EndingsSplits" },
                    { "Boss_Server", true, "Defeat The Server", "Choice_Rest" },
                    { "Ending_Rest", true, "ENDING - Rest", "Choice_Rest" },
                    
    };

    vars.Uhara.Settings.Create(_settings);
}

init
{
    vars.Utils = vars.Uhara.CreateTool("Unity", "Utils");
    vars.Instance = vars.Uhara.CreateTool("Unity", "IL2CPP", "Instance");

    // In-game timer and Game Active instances
    vars.Instance.Watch<float>("Playtime", "CarpenterScripts::GlobalReferences", "m_instance", "DataStore", "m_data", "m_playtime");
    vars.Instance.Watch<int>("GameActive", "CarpenterScripts::GlobalReferences", "m_instance", "GameState", "m_activeState");

    // Inventory, memento, progression, UI and enemy-set instances
    vars.Instance.Watch<IntPtr>("InventoryItems", "CarpenterScripts::GlobalReferences", "m_instance", "DataStore", "m_characterInventory", "m_items");
    vars.Instance.Watch<IntPtr>("SpecialItems", "CarpenterScripts::GlobalReferences", "m_instance", "DataStore", "m_characterInventory", "m_specialItems");
    vars.Instance.Watch<IntPtr>("Mementos", "CarpenterScripts::GlobalReferences", "m_instance", "DataStore", "m_characterInventory", "m_artifactItems");
    vars.Instance.Watch<IntPtr>("StashItems", "CarpenterScripts::GlobalReferences", "m_instance", "StashInventory", "m_items");
    vars.Instance.Watch<bool>("SewerFlowAOpen", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_Sewer_Flow_A_Open", "m_value");
    vars.Instance.Watch<bool>("SewerFlowBOpen", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_Sewer_Flow_B_Open", "m_value");
    vars.Instance.Watch<bool>("SewerFlowCOpen", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_Sewer_Flow_C_Open", "m_value");    
    vars.Instance.Watch<bool>("TunnelBossDefeated", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_Outskirts_Tunnel_Boss_Defeated", "m_value");
    vars.Instance.Watch<bool>("TunnelBossActive", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_Outskirts_Tunnel_Boss_Active", "m_value");
    vars.Instance.Watch<bool>("EddieSpared", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_EddieSpared", "m_value");
    vars.Instance.Watch<bool>("PursuerActive", "CarpenterScripts::GlobalReferences", "m_instance", "Variables", "Progression", "PV_Park_Pursuer_Active", "m_value");
    vars.Instance.Watch<IntPtr>("ExaminableAnchor", "CarpenterScripts::GlobalReferences", "m_instance", "Anchors", "Generic", "ExaminableAnchor");
    vars.Instance.Watch<IntPtr>("NearbyInteractableAnchor", "CarpenterScripts::GlobalReferences", "m_instance", "Anchors", "Generic", "NearbyInteractableAnchor");
    vars.Instance.Watch<int>("EndingState", "CarpenterScripts::GameCompletionSummary", "m_gameEndingState");
    vars.Instance.Watch<bool>("cutsceneActive", "CarpenterScripts::GameCutsceneManager", "m_cutsceneActive");
    vars.Instance.Watch<IntPtr>("Enemies", "CarpenterScripts::GlobalReferences", "m_instance", "Sets", "Generic", "EnemyPresenceSet", "m_items");
    vars.Instance.Watch<IntPtr>("EnemiesAlt", "CarpenterScripts::EnemyPresenceSet", "m_items");

    // Current-instance defaults
    current.ActiveScene = "";
    current.cutsceneActive = false;
    current.Enemies = IntPtr.Zero;
    current.EnemiesAlt = IntPtr.Zero;
    current.Mementos = IntPtr.Zero;
    current.EddieExam = IntPtr.Zero;
    current.EddieNear = IntPtr.Zero;
    current.EddieClosedAt = DateTime.MinValue;
    current.EddieNearClosedAt = DateTime.MinValue;
    vars.TotalTime = 0.0f;
    vars.LastPlaytime = 0.0f;
    current.InvSize = -1;
    current.SpecialSize = -1;
    current.MementoSize = -1;
    current.StashSize = -1;
}

start
{
    vars.TotalTime = 0.0f;
    return old.ActiveScene != "Outskirts_Diner_Interior" && current.ActiveScene == "Outskirts_Diner_Interior";
}

onStart
{
    vars.CompletedSplits.Clear();
    vars.PendingSplits.Clear();
    vars.ItemNames.Clear();
    vars.ItemCounts.Clear();
    vars.TotalTime = 0.0f;
    vars.LastPlaytime = 0.0f;
    current.EddieExam = IntPtr.Zero;
    current.EddieNear = IntPtr.Zero;
    current.EddieClosedAt = DateTime.MinValue;
    current.EddieNearClosedAt = DateTime.MinValue;
    current.InvSize = -1;
    current.SpecialSize = -1;
    current.MementoSize = -1;
    current.StashSize = -1;
    vars.PrevStashEntries.Clear();
    vars.EddieSceneSeen = false;
    vars.BossSeen.Clear();
}

update
{
    vars.Uhara.Update();

    string scene = vars.Utils.GetActiveSceneName2();
    if (String.IsNullOrWhiteSpace(scene)) scene = vars.Utils.GetActiveSceneName();
    if (!String.IsNullOrWhiteSpace(scene) && scene != "UserPreferencesManager") current.ActiveScene = scene;

    if (current.ActiveScene == "Nightmare_Studio_Alice_Exterior") vars.EddieSceneSeen = true;

    if (current.GameActive != 0)
    {
        if (current.Playtime < vars.LastPlaytime) vars.TotalTime += vars.LastPlaytime - current.Playtime;
        vars.LastPlaytime = current.Playtime;

        // Stash transfers raise the inventory size, so skip anything that came from the box.
        IntPtr stash = current.StashItems;
        int stashSize = stash != IntPtr.Zero ? vars.Resolver.Read<int>(stash + 0x18) : 0;
        current.StashSize = stashSize;
        bool stashMovedOut = old.StashSize >= 0 && stashSize < old.StashSize;

        var currentStashEntries = new List<IntPtr>();
        if (stash != IntPtr.Zero)
        {
            IntPtr stashArray = vars.Resolver.Read<IntPtr>(stash + 0x10);
            if (stashArray != IntPtr.Zero && stashSize >= 0 && stashSize <= 128)
                for (int s = 0; s < stashSize; s++) currentStashEntries.Add(vars.Resolver.Read<IntPtr>(stashArray + 0x20 + s * 8));
        }

        bool stashBaseline = old.StashSize < 0;

        if (stashSize != old.StashSize && stashSize > 0 && stashSize <= 128
            && !vars.CompletedSplits.Contains("Ring_Box_Opened")
            && settings.ContainsKey("Ring_Box_Opened") && settings["Ring_Box_Opened"])
        {
            for (int s = 0; s < currentStashEntries.Count; s++)
            {
                IntPtr maybeRing = currentStashEntries[s];
                if (maybeRing == IntPtr.Zero) continue;

                IntPtr ringDef = vars.Resolver.Read<IntPtr>(maybeRing + 0x18);
                IntPtr ringCached = ringDef != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(ringDef + 0x10) : IntPtr.Zero;
                IntPtr ringField = ringCached != IntPtr.Zero ? ringCached + 0x38 : IntPtr.Zero;
                IntPtr ringPtr = ringField != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(ringField) : IntPtr.Zero;

                string ringName = ringPtr != IntPtr.Zero ? vars.Resolver.ReadString(256, ReadStringType.UTF8, ringPtr) : null;
                if (ringField != IntPtr.Zero && (String.IsNullOrWhiteSpace(ringName) || ringName.Length > 96))
                    ringName = vars.Resolver.ReadString(256, ReadStringType.UTF8, ringField);

                if (ringName != "Misc_Ring_Eddie") continue;

                vars.CompletedSplits.Add("Ring_Box_Opened");
                if (!stashBaseline) vars.PendingSplits.Add("Ring_Box_Opened");
                break;
            }
        }

        // Inventory Items
        if (current.InventoryItems != IntPtr.Zero)
        {
            IntPtr inv = current.InventoryItems;
            IntPtr array = vars.Resolver.Read<IntPtr>(inv + 0x10);
            int size = vars.Resolver.Read<int>(inv + 0x18);
            current.InvSize = size;

            if (array != IntPtr.Zero && size >= 0 && size <= 128)
            {
                bool primed = old.InvSize >= 0;
                var deferred = new List<IntPtr>();

                vars.SeenNow.Clear();

                for (int i = 0; i < size; i++)
                {
                    IntPtr seen = vars.Resolver.Read<IntPtr>(array + 0x20 + i * 8);
                    if (seen == IntPtr.Zero) continue;
                    vars.SeenNow.Add(seen);
                }

                foreach (IntPtr entry in vars.SeenNow)
                {
                    if (!primed) continue;
                    if (vars.SeenPrev.Contains(entry)) continue;
                    if (stashMovedOut || vars.PrevStashEntries.Contains(entry)) continue;

                    IntPtr def = vars.Resolver.Read<IntPtr>(entry + 0x18);
                    IntPtr cached = def != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(def + 0x10) : IntPtr.Zero;
                    IntPtr nameField = cached != IntPtr.Zero ? cached + 0x38 : IntPtr.Zero;
                    IntPtr namePtr = nameField != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(nameField) : IntPtr.Zero;

                    string name = namePtr != IntPtr.Zero ? vars.Resolver.ReadString(256, ReadStringType.UTF8, namePtr) : null;
                    if (nameField != IntPtr.Zero && (String.IsNullOrWhiteSpace(name) || name.Length > 96))
                        name = vars.Resolver.ReadString(256, ReadStringType.UTF8, nameField);

                    if (String.IsNullOrWhiteSpace(name)) { deferred.Add(entry); continue; }
                    if (name.Length > 96) continue;

                    vars.Uhara.Log("Item added: inventory " + name);

                    string key = name;

                    if (name == "Misc_Ring_Box_Star_1")
                    {
                        string starScene = current.ActiveScene;

                        if (starScene == "Downtown_Rabbit_Hole_Interior_Bar") key = "Star_RabbitHole";
                        else if (starScene == "Downtown_Caravan_Hole") key = "Star_DiggerHole";
                        else if (starScene == "Motel_Interior_Bungalo_3") key = "Star_MotelRoom3";
                        else if (starScene == "Downtown_Mess_Hall") key = "Star_ChurchCowboy";
                        else if (starScene == "Studio_Exterior_Entrance") key = "Star_ThelendNPC";
                    }
                    else if (name == "Misc_Ring_Eddie")
                    {
                        key = "Ring_Box_Opened";
                    }
                    else if (settings.ContainsKey(name + "_1"))
                    {
                        int count = 0;
                        bool found = false;

                        for (int item = 0; item < vars.ItemNames.Count; item++)
                        {
                            if (vars.ItemNames[item] == name)
                            {
                                count = vars.ItemCounts[item];
                                vars.ItemCounts[item] = count + 1;
                                found = true;
                                break;
                            }
                        }

                        if (!found)
                        {
                            vars.ItemNames.Add(name);
                            vars.ItemCounts.Add(1);
                        }

                        key = name + "_" + (count + 1);
                    }

                    if (settings.ContainsKey(key) && settings[key] && !vars.CompletedSplits.Contains(key))
                    {
                        vars.CompletedSplits.Add(key);
                        vars.PendingSplits.Add(key);
                    }
                }

                vars.SeenPrev.Clear();
                foreach (IntPtr seenEntry in vars.SeenNow) vars.SeenPrev.Add(seenEntry);
                for (int d = 0; d < deferred.Count; d++) vars.SeenPrev.Remove(deferred[d]);
            }
        }

        // Special items
        if (current.SpecialItems != IntPtr.Zero)
        {
            IntPtr inv = current.SpecialItems;
            IntPtr array = vars.Resolver.Read<IntPtr>(inv + 0x10);
            int size = vars.Resolver.Read<int>(inv + 0x18);
            current.SpecialSize = size;

            if (old.SpecialSize >= 0 && size > old.SpecialSize && size > 0 && size <= 128 && array != IntPtr.Zero)
            {
                int newCount = size - old.SpecialSize;

                for (int i = size - newCount; i < size; i++)
                {
                    IntPtr entry = vars.Resolver.Read<IntPtr>(array + 0x20 + i * 8);
                    if (entry == IntPtr.Zero) break;

                    IntPtr def = vars.Resolver.Read<IntPtr>(entry + 0x18);
                    IntPtr cached = def != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(def + 0x10) : IntPtr.Zero;
                    IntPtr nameField = cached != IntPtr.Zero ? cached + 0x38 : IntPtr.Zero;
                    IntPtr namePtr = nameField != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(nameField) : IntPtr.Zero;

                    string name = namePtr != IntPtr.Zero ? vars.Resolver.ReadString(256, ReadStringType.UTF8, namePtr) : null;
                    if (nameField != IntPtr.Zero && (String.IsNullOrWhiteSpace(name) || name.Length > 96))
                        name = vars.Resolver.ReadString(256, ReadStringType.UTF8, nameField);

                    if (String.IsNullOrWhiteSpace(name)) { current.SpecialSize = old.SpecialSize; continue; }
                    if (name.Length > 96) continue;

                    vars.Uhara.Log("Item added: special " + name);

                    string key = name;
                    if (settings.ContainsKey(name + "_1"))
                    {
                        int count = 0;
                        bool found = false;

                        for (int item = 0; item < vars.ItemNames.Count; item++)
                        {
                            if (vars.ItemNames[item] == name)
                            {
                                count = vars.ItemCounts[item];
                                vars.ItemCounts[item] = count + 1;
                                found = true;
                                break;
                            }
                        }

                        if (!found)
                        {
                            vars.ItemNames.Add(name);
                            vars.ItemCounts.Add(1);
                        }

                        key = name + "_" + (count + 1);
                    }

                    if (settings.ContainsKey(key) && settings[key] && !vars.CompletedSplits.Contains(key))
                    {
                        vars.CompletedSplits.Add(key);
                        vars.PendingSplits.Add(key);
                    }
                }
            }
        }

        // Mementos
        if (current.Mementos != IntPtr.Zero)
        {
            IntPtr inv = current.Mementos;
            IntPtr array = vars.Resolver.Read<IntPtr>(inv + 0x10);
            int size = vars.Resolver.Read<int>(inv + 0x18);
            current.MementoSize = size;

            if (old.MementoSize >= 0 && size > old.MementoSize && size > 0 && size <= 128 && array != IntPtr.Zero)
            {
                int newCount = size - old.MementoSize;

                for (int i = size - newCount; i < size; i++)
                {
                    IntPtr entry = vars.Resolver.Read<IntPtr>(array + 0x20 + i * 8);
                    if (entry == IntPtr.Zero) break;

                    IntPtr def = vars.Resolver.Read<IntPtr>(entry + 0x18);
                    IntPtr cached = def != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(def + 0x10) : IntPtr.Zero;
                    IntPtr nameField = cached != IntPtr.Zero ? cached + 0x38 : IntPtr.Zero;
                    IntPtr namePtr = nameField != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(nameField) : IntPtr.Zero;

                    string name = namePtr != IntPtr.Zero ? vars.Resolver.ReadString(256, ReadStringType.UTF8, namePtr) : null;
                    if (nameField != IntPtr.Zero && (String.IsNullOrWhiteSpace(name) || name.Length > 96))
                        name = vars.Resolver.ReadString(256, ReadStringType.UTF8, nameField);

                    if (String.IsNullOrWhiteSpace(name)) { current.MementoSize = old.MementoSize; continue; }
                    if (name.Length > 96) continue;
                    if (!name.StartsWith("Artifact_")) continue;

                    vars.Uhara.Log("Item added: memento " + name);

                    string key = name;
                    if (settings.ContainsKey(name + "_1"))
                    {
                        int count = 0;
                        bool found = false;

                        for (int item = 0; item < vars.ItemNames.Count; item++)
                        {
                            if (vars.ItemNames[item] == name)
                            {
                                count = vars.ItemCounts[item];
                                vars.ItemCounts[item] = count + 1;
                                found = true;
                                break;
                            }
                        }

                        if (!found)
                        {
                            vars.ItemNames.Add(name);
                            vars.ItemCounts.Add(1);
                        }

                        key = name + "_" + (count + 1);
                    }

                    if (settings.ContainsKey(key) && settings[key] && !vars.CompletedSplits.Contains(key))
                    {
                        vars.CompletedSplits.Add(key);
                        vars.PendingSplits.Add(key);
                    }
                }
            }
        }

        vars.PrevStashEntries.Clear();
        for (int s = 0; s < currentStashEntries.Count; s++) vars.PrevStashEntries.Add(currentStashEntries[s]);
    }
    else
    {
        current.InvSize = -1;
        current.SpecialSize = -1;
        current.MementoSize = -1;
        current.StashSize = -1;
        vars.PrevStashEntries.Clear();
        vars.PendingSplits.Clear();
    }
}

split
{
    if (current.GameActive != 0)
    {
        // Pending item split detected in update
        if (vars.PendingSplits.Count > 0)
        {
            string key = vars.PendingSplits[0];
            vars.PendingSplits.RemoveAt(0);
            vars.Uhara.Log("Split fired: " + key);
            return true;
        }

        // Shoot: the target clears ~475 ms after the examine prompt, same frame on Leave.
        if (current.ActiveScene == "Nightmare_Studio_Alice_Exterior")
        {
            IntPtr exam = current.ExaminableAnchor != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(current.ExaminableAnchor + 0x18) : IntPtr.Zero;
            IntPtr near = current.NearbyInteractableAnchor != IntPtr.Zero ? vars.Resolver.Read<IntPtr>(current.NearbyInteractableAnchor + 0x18) : IntPtr.Zero;

            if (exam != IntPtr.Zero && old.EddieExam == IntPtr.Zero)
            {
                current.EddieClosedAt = DateTime.MinValue;
                current.EddieNearClosedAt = DateTime.MinValue;
            }

            bool examClosed = exam == IntPtr.Zero && old.EddieExam != IntPtr.Zero;
            bool nearClosed = near == IntPtr.Zero && old.EddieNear != IntPtr.Zero;

            current.EddieExam = exam;
            current.EddieNear = near;

            if (examClosed) current.EddieClosedAt = DateTime.UtcNow;
            if (nearClosed) current.EddieNearClosedAt = DateTime.UtcNow;

            if (current.EddieClosedAt != DateTime.MinValue && current.EddieNearClosedAt != DateTime.MinValue && !vars.CompletedSplits.Contains("Shoot_Eddie"))
            {
                double gap = (current.EddieNearClosedAt - current.EddieClosedAt).TotalMilliseconds;

                if (gap >= 250 && gap <= 5000)
                {
                    vars.CompletedSplits.Add("Shoot_Eddie");
                    if (settings.ContainsKey("Shoot_Eddie") && settings["Shoot_Eddie"])
                    {
                        vars.Uhara.Log("Split fired: Shoot_Eddie");
                        return true;
                    }
                }
                else
                {
                    current.EddieClosedAt = DateTime.MinValue;
                    current.EddieNearClosedAt = DateTime.MinValue;
                }
            }
        }
        else
        {
            current.EddieExam = IntPtr.Zero;
            current.EddieNear = IntPtr.Zero;
            current.EddieClosedAt = DateTime.MinValue;
            current.EddieNearClosedAt = DateTime.MinValue;
        }

        if (current.EddieSpared && vars.EddieSceneSeen && settings.ContainsKey("Leave_Eddie") && settings["Leave_Eddie"] && !vars.CompletedSplits.Contains("Leave_Eddie"))
        {
            vars.Uhara.Log("Split fired: Leave_Eddie");
            vars.CompletedSplits.Add("Leave_Eddie");
            return true;
        }

        // Enemy set: GlobalReferences.m_instance.Sets.Generic.EnemyPresenceSet.m_items
        // Boss rule: a type-3 presence wins, else the highest max (the Sheriff is type 0).
        IntPtr enemiesRoot = current.Enemies;
        if (enemiesRoot == IntPtr.Zero) enemiesRoot = current.EnemiesAlt;

        bool sheriffScene = current.ActiveScene.StartsWith("Sheriff_Lobby");
        bool bossScene = false;
        string bossKey = "";

        foreach (string bossSceneName in vars.BossScenes.Keys)
            if (current.ActiveScene.StartsWith(bossSceneName))
            {
                bossScene = true;
                bossKey = vars.BossScenes[bossSceneName];
                break;
            }

        if (enemiesRoot != IntPtr.Zero)
        {
            int enemySize = vars.Resolver.Read<int>(enemiesRoot + 0x18);

            if (enemySize > 0 && enemySize <= 64)
            {
                IntPtr array = vars.Resolver.Read<IntPtr>(enemiesRoot + 0x10);

                if (array != IntPtr.Zero)
                {
                    IntPtr boss = IntPtr.Zero;
                    int bossType = -1, bossMax = 0, bossHp = 0;
                    bool valid = true;

                    for (int i = 0; i < enemySize; i++)
                    {
                        IntPtr enemy = vars.Resolver.Read<IntPtr>(array + 0x20 + i * 8);
                        if (enemy == IntPtr.Zero) { valid = false; break; }

                        IntPtr healthPtr = vars.Resolver.Read<IntPtr>(enemy + 0x40);
                        if (healthPtr == IntPtr.Zero) continue; // presence marker, not a character

                        int type = vars.Resolver.Read<int>(enemy + 0x38);
                        int max = vars.Resolver.Read<int>(healthPtr + 0x20);
                        int hp = vars.Resolver.Read<int>(healthPtr + 0xAC);

                        // Type-3 wins, else highest max. At equal max the living presence beats a dead one:
                        // a killed boss leaves its frame in the set at max, so the corpse would win the tie.
                        if (boss == IntPtr.Zero || (type == 3 && bossType != 3) || (type != 3 && bossType != 3
                             && (max > bossMax || (max == bossMax && hp > 0 && bossHp <= 0))))
                        {
                            boss = enemy;
                            bossType = type;
                            bossMax = max;
                            bossHp = hp;
                        }
                    }

                    if (valid && vars.Resolver.Read<IntPtr>(enemiesRoot + 0x10) == array && vars.Resolver.Read<int>(enemiesRoot + 0x18) == enemySize)
                    {
                        // Outside a known boss scene, only a type-3 presence counts.
                        if (!bossScene && bossType != 3) boss = IntPtr.Zero;

                        // Church chapel: the 35 HP Faceless is a decoy, the real boss is 100.
                        if (current.ActiveScene.StartsWith("Nightmare_Church_Chapel") && bossMax < 100) boss = IntPtr.Zero;

                        // Alley sewer: the 380 HP Fogshambler; the lingering 60 HP Shadow must not win.
                        if (current.ActiveScene.StartsWith("Downtown_Market_St_Alley_Sewer") && bossMax < 300) boss = IntPtr.Zero;

                        // Town hall: 35-45 HP waves precede the 325 boss, so floor at 100.
                        if (current.ActiveScene.StartsWith("Park_Townhall_Assembly_Hall") && bossMax < 100) boss = IntPtr.Zero;

                        // General Boss Split
                        if (boss != IntPtr.Zero)
                        {
                            // Only count a boss once seen alive. Dead presences stay at hp=0, so a reset would
                            // otherwise re-fire the split on the corpse.
                            if (bossHp > 0) vars.BossSeen.Add(bossKey);

                            // Fires when the chosen presence dies. The Sheriff keeps a 100 floor so the 45
                            // deputy cannot trip it; the Town hall also needs PV_Park_Pursuer_Active.
                            if (bossKey != "" && bossHp <= 0 && bossHp < bossMax && !vars.CompletedSplits.Contains(bossKey)
                                && vars.BossSeen.Contains(bossKey) && (!sheriffScene || bossMax >= 100)
                                && (!current.ActiveScene.StartsWith("Park_Townhall_Assembly_Hall") || current.PursuerActive))
                            {
                                vars.CompletedSplits.Add(bossKey);

                                // settings[bossKey] already requires every ancestor (Boss_Server sits under
                                // Endings -> Choice_Rest), so no extra gating is needed here.
                                if (settings.ContainsKey(bossKey) && settings[bossKey])
                                {
                                    vars.Uhara.Log("Split fired: " + bossKey);
                                    return true;
                                }
                            }
                        }
                    }
                }
            }
        }

        // Tunnel boss
        if (current.ActiveScene.StartsWith("Outskirts_Tunnel") && old.TunnelBossActive && !old.TunnelBossDefeated 
            && current.TunnelBossDefeated && !vars.CompletedSplits.Contains("Boss_Mantis"))
        {
            vars.CompletedSplits.Add("Boss_Mantis");
            if (settings.ContainsKey("Boss_Mantis") && settings["Boss_Mantis"]) 
            {
                vars.Uhara.Log("Split fired: Boss_Mantis");
                return true;
            }
        }

        // Rabbit Hole cutscene
        if (current.ActiveScene == "Motel_Interior_Shop_Basement" && current.cutsceneActive && !vars.CompletedSplits.Contains("RabbitHoleCutscene"))
        {
            vars.CompletedSplits.Add("RabbitHoleCutscene");

            if (settings.ContainsKey("RabbitHoleCutscene") && settings["RabbitHoleCutscene"]) 
            { 
                vars.Uhara.Log("Split fired: RabbitHoleCutscene"); 
                return true; 
            }
        }

        // Cable car arrival on the mountain
        if (old.ActiveScene == "Downtown_Peak_Gondola" && current.ActiveScene == "Peak_Cable_Station_Main" && !vars.CompletedSplits.Contains("CableCar_Mountain"))
        {
            vars.CompletedSplits.Add("CableCar_Mountain");

            if (settings.ContainsKey("CableCar_Mountain") && settings["CableCar_Mountain"]) 
            {
                vars.Uhara.Log("Split fired: CableCar_Mountain");
                return true; 
            }
        }

        // Leave ending
        if (current.EndingState == 1 && !vars.CompletedSplits.Contains("Ending_Leave"))
        {
            vars.CompletedSplits.Add("Ending_Leave");

            if (settings.ContainsKey("Ending_Leave") && settings["Ending_Leave"]) 
            {
                vars.Uhara.Log("Split fired: Ending_Leave");
                return true; 
            }
        }

        // Rest ending
        if (current.EndingState == 2 && !vars.CompletedSplits.Contains("Ending_Rest"))
        {
            vars.CompletedSplits.Add("Ending_Rest");

            if (settings.ContainsKey("Ending_Rest") && settings["Ending_Rest"])
            {
                vars.Uhara.Log("Split fired: Ending_Rest");
                return true;
            }
        }

        // Live ending
        if (current.EndingState == 3 && !vars.CompletedSplits.Contains("Ending_Live"))
        {
            vars.CompletedSplits.Add("Ending_Live");

            if (settings.ContainsKey("Ending_Live") && settings["Ending_Live"])
            {
                vars.Uhara.Log("Split fired: Ending_Live");
                return true;
            }
        }

        // Sluice gate flows
        if (current.SewerFlowAOpen && settings.ContainsKey("Sewer_Flow_A") && settings["Sewer_Flow_A"] && !vars.CompletedSplits.Contains("Sewer_Flow_A")) 
        { 
            vars.CompletedSplits.Add("Sewer_Flow_A"); 
            vars.Uhara.Log("Split fired: Sewer_Flow_A"); 
            return true; 
        }
        if (current.SewerFlowBOpen && settings.ContainsKey("Sewer_Flow_B") && settings["Sewer_Flow_B"] && !vars.CompletedSplits.Contains("Sewer_Flow_B")) 
        { 
            vars.CompletedSplits.Add("Sewer_Flow_B"); 
            vars.Uhara.Log("Split fired: Sewer_Flow_B"); 
            return true; 
        }
        if (current.SewerFlowCOpen && settings.ContainsKey("Sewer_Flow_C") && settings["Sewer_Flow_C"] && !vars.CompletedSplits.Contains("Sewer_Flow_C")) 
        { 
            vars.CompletedSplits.Add("Sewer_Flow_C"); 
            vars.Uhara.Log("Split fired: Sewer_Flow_C"); 
            return true; 
        }
    }
}

isLoading
{
    return true;
}

gameTime
{
    return TimeSpan.FromSeconds(vars.LastPlaytime + vars.TotalTime);
}

reset
{
    return settings.ContainsKey("AutoReset") && settings["AutoReset"] && current.ActiveScene == "IntroScene"
        && !String.IsNullOrEmpty(old.ActiveScene) && old.ActiveScene != "IntroScene";
}

onReset
{
    vars.TotalTime = 0.0f;
    vars.LastPlaytime = 0.0f;
}