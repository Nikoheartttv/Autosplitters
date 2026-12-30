// Final Fantasy: Resonance Autosplitter by Nikoheart
// Original findings and start to the autosplitter by lyra_ven / RomanJ55
// Complete rewrite and expansion by Nikoheart

state("FFRS-Win64-Shipping"){}

startup
{
    Assembly.Load(File.ReadAllBytes("Components/uhara10")).CreateInstance("Main");
    vars.Uhara.AlertLoadless();
    vars.Uhara.Settings.CreateFromXml("Components/FinalFantasyResonance.Splits.xml");
    vars.TalkSequenceMappings = new Dictionary<string, string>
    {
        // if this gets too big in the future store it in an external file, a .csv or similar?
        { "SEQ_Ev_C08_817_01", "CDPhase1" },
        { "SEQ_C08_819_01", "CDPhase2" },
        { "SEQ_C01_025_01", "Goblins" }
    };
    vars.CompletedSplits = new HashSet<string>();
    vars.encounterKey = "";
    vars.victoryConfirmed = false;
    vars.finalBossZeroHp = false;
    vars.finalBossFlash = false;
    vars.lastRoster = "";
    vars.innFade = false;
}

init
{
    vars.Utils = vars.Uhara.CreateTool("UnrealEngine", "Utils");
    vars.Events = vars.Uhara.CreateTool("UnrealEngine", "Events");
    vars.Events.FunctionFlag("SolFinalBossFlash", "CPP_BtlDelEventUnit", null, "OnExecuteUpdateDeadState");

    // UWorld subsystems: array +0x930, count +0x938 (0x18-byte entries: class +0x00, instance +0x08)
    vars.FindWorldSubsystem = (Func<IntPtr, string, IntPtr>)((worldPtr, className) =>
    {
        if (worldPtr == IntPtr.Zero) return IntPtr.Zero;

        IntPtr subsystems = vars.Resolver.Read<IntPtr>(worldPtr + 0x930);
        int count = vars.Resolver.Read<int>(worldPtr + 0x938);
        for (int i = 0; i < count && i < 128; i++)
        {
            IntPtr subsystemEntry = subsystems + i * 0x18;
            IntPtr classPtr = vars.Resolver.Read<IntPtr>(subsystemEntry);
            if (classPtr == IntPtr.Zero) continue;

            string subsystemClassName = vars.Utils.FNameToString(vars.Resolver.Read<uint>(classPtr + 0x18));
            if (subsystemClassName == className) return vars.Resolver.Read<IntPtr>(subsystemEntry + 0x08);
        }
        return IntPtr.Zero;
    });

    // UGameInstance subsystems: array +0x108, count +0x110 (same entry layout)
    vars.FindGameInstanceSubsystem = (Func<IntPtr, string, IntPtr>)((gameInstancePtr, className) =>
    {
        if (gameInstancePtr == IntPtr.Zero) return IntPtr.Zero;

        IntPtr subsystems = vars.Resolver.Read<IntPtr>(gameInstancePtr + 0x108);
        int count = vars.Resolver.Read<int>(gameInstancePtr + 0x110);
        for (int i = 0; i < count && i < 128; i++)
        {
            IntPtr subsystemEntry = subsystems + i * 0x18;
            IntPtr classPtr = vars.Resolver.Read<IntPtr>(subsystemEntry);
            if (classPtr == IntPtr.Zero) continue;

            string subsystemClassName = vars.Utils.FNameToString(vars.Resolver.Read<uint>(classPtr + 0x18));
            if (subsystemClassName == className) return vars.Resolver.Read<IntPtr>(subsystemEntry + 0x08);
        }
        return IntPtr.Zero;
    });

    // World Name + pointers
    vars.Resolver.Watch<IntPtr>("WorldPtr", vars.Utils.GWorld);
    vars.Resolver.Watch<uint>("GWorldName", vars.Utils.GWorld, 0x18);
    current.World = "";

    // GameInstance pointer via GEngine + 0x1248; subsystems resolved by class name in update
    vars.Resolver.Watch<IntPtr>("GIPtr", vars.Utils.GEngine, 0x1248);
    current.Task = "";
    current.Movie = null; // null on the first tick so a script reload mid-movie is not treated as a transition
    current.TalkEvent = "";
    current.TalkEventSequence = null; // null on the first tick so a script reload mid-sequence is not treated as a transition

    // World subsystem pointers (cached per UWorld) and state read from them in update
    current.WorldPtr = IntPtr.Zero;
    current.UIBattleSubsystem = IntPtr.Zero;
    current.BtlManager = IntPtr.Zero;
    // GameInstance subsystem pointers (cached per UGameInstance)
    current.GIPtr = IntPtr.Zero;
    current.MovieSubsystem = IntPtr.Zero;
    current.TalkEventSubsystem = IntPtr.Zero;
    current.TaskManager = IntPtr.Zero;
    current.GameWidgetManager = IntPtr.Zero;
    current.NewGameConfirmed = false;
    current.FadeManager = IntPtr.Zero;
    current.ScreenFade = 0f;
    current.SaveDataManager = IntPtr.Zero;
    current.Money = 0;
    current.DuringBattle = false;
    current.BtlUnitCount = 0;
}

onStart
{
    vars.CompletedSplits.Clear();
    vars.encounterKey = "";
    vars.victoryConfirmed = false;
    vars.finalBossZeroHp = false;
    vars.finalBossFlash = false;
    vars.lastRoster = "";
    vars.innFade = false;
    timer.IsGameTimePaused = true;
}

start
{
    // Start on the first input on Yes in the New Game confirmation dialog (index 0 = Yes)
    // (DialogTag UI.Dialog.Box.Title.Difficulty, ChoiceTag UI.Dialog.Choice.YesNo).
    if (!old.NewGameConfirmed && current.NewGameConfirmed)
    {
        vars.Uhara.Log("[FFRS] New game confirmed: Yes");
        return true;
    }
    return false;
    // Old world-transition start, kept for reference:
    // return old.World == "MUCHA_Title" && current.World == "Com_00Com_45_PL";
}

update
{
    vars.Uhara.Update();

    var world = vars.Utils.FNameToString(current.GWorldName);
    if (!string.IsNullOrEmpty(world) && world != "None") current.World = world;
    if (old.World != current.World) vars.Uhara.Log("[FFRS] World: " + old.World + " -> " + current.World);

    // Resolve world/GameInstance subsystems by class name when their pointers change
    if (old.WorldPtr != current.WorldPtr)
    {
        current.UIBattleSubsystem = vars.FindWorldSubsystem(current.WorldPtr, "CPP_UI_BattleSubsystem");
        current.BtlManager = vars.FindWorldSubsystem(current.WorldPtr, "CPP_BtlManager");
    }

    if (old.GIPtr != current.GIPtr)
    {
        current.MovieSubsystem = vars.FindGameInstanceSubsystem(current.GIPtr, "CPP_MovieSubsystem");
        current.TalkEventSubsystem = vars.FindGameInstanceSubsystem(current.GIPtr, "CPP_TalkEventSubsystem");
        current.TaskManager = vars.FindGameInstanceSubsystem(current.GIPtr, "CPP_TaskManager");
        current.GameWidgetManager = vars.FindGameInstanceSubsystem(current.GIPtr, "CPP_GameWidgetManagerSubsystem");
        current.FadeManager = vars.FindGameInstanceSubsystem(current.GIPtr, "CPP_FadeManager");
        current.SaveDataManager = vars.FindGameInstanceSubsystem(current.GIPtr, "CPP_MuchaSaveDataManager");
    }

    // Read state from resolved subsystems (task, movie, talk event/sequence)
    var task = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.TaskManager + 0x38, 0x18));
    current.Task = (string.IsNullOrEmpty(task) || task == "None") ? "" : task;
    var movie = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.MovieSubsystem + 0x30, 0x370, 0xF0, 0x18));
    current.Movie = (string.IsNullOrEmpty(movie) || movie == "None") ? "" : movie;
    var talkEvent = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.TalkEventSubsystem + 0x58, 0x30, 0x38, 0x10, 0x18));
    current.TalkEvent = (string.IsNullOrEmpty(talkEvent) || talkEvent == "None") ? "" : talkEvent;
    // sequence offsets only exist on CPP_TalkEventSequence; other talk events (e.g. tutorials) read garbage FNames
    var talkSequence = "";
    if (talkEvent == "CPP_TalkEventSequence")
        talkSequence = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.TalkEventSubsystem + 0x58, 0x30, 0x38, 0x2E0, 0x2F0, 0x18));
    current.TalkEventSequence = (string.IsNullOrEmpty(talkSequence) || talkSequence == "None") ? "" : talkSequence;

    // New Game confirmation dialog: GameWidgetManager+0x98 -> DialogManager
    // DialogDelData (+0x28): DialogTag FName (+0x0), ChoiceTag FName (+0x8),
    // IsDecidedItem bool (+0x10), DecidedItemIndex int (+0x14)
    // True while the dialog's Yes (index 0) is selected; start takes the false -> true edge.
    current.NewGameConfirmed =
        vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.GameWidgetManager + 0x98, 0x28)) == "UI.Dialog.Box.Title.Difficulty" &&
        vars.Resolver.Read<bool>(current.GameWidgetManager + 0x98, 0x38) &&
        vars.Resolver.Read<int>(current.GameWidgetManager + 0x98, 0x3C) == 0;

    // Battle UI state
    current.DuringBattle = vars.Resolver.Read<bool>(current.UIBattleSubsystem + 0x80); // bDuringBattle

    // Battle unit count from BtlManager+0x48 (m_pUnitManager) -> +0x30 (m_UnitList count)
    current.BtlUnitCount = vars.Resolver.Read<int>(current.BtlManager + 0x48, 0x30);

    // Screen fade from CPP_FadeManager -> m_FadeScreens[0] (1 = fully black, 0 = faded in)
    current.ScreenFade = vars.Resolver.Read<float>(current.FadeManager + 0x30, 0x0, 0xC8);

    // Money from CPP_MuchaSaveDataManager+0x60 (m_pGameSaveData) -> +0x28 (FSaveData_Player.currentMoney)
    current.Money = vars.Resolver.Read<int>(current.SaveDataManager + 0x60, 0x28);

    // Inn rest fades to black but is not a load; detect the transition into SEQ_Inn_Accept, clearing once it starts fading back in
	if (old.TalkEventSequence != null && old.TalkEventSequence != "SEQ_Inn_Accept" &&
    current.TalkEventSequence == "SEQ_Inn_Accept") vars.innFade = true;
    else if (vars.innFade && current.ScreenFade < old.ScreenFade) vars.innFade = false;

    // Log state changes
    if (old.Task != current.Task) vars.Uhara.Log("[FFRS] Task: " + old.Task + " -> " + current.Task);
    if (old.Movie != current.Movie) vars.Uhara.Log("[FFRS] Movie: " + old.Movie + " -> " + current.Movie);
    if (old.TalkEvent != current.TalkEvent) vars.Uhara.Log("[FFRS] TalkEvent: " + old.TalkEvent + " -> " + current.TalkEvent);
    if (old.TalkEventSequence != current.TalkEventSequence) vars.Uhara.Log("[FFRS] TalkEventSequence: " + old.TalkEventSequence + " -> " + current.TalkEventSequence);
    if (old.NewGameConfirmed != current.NewGameConfirmed) vars.Uhara.Log("[FFRS] NewGameConfirmed: " + old.NewGameConfirmed + " -> " + current.NewGameConfirmed);
    if (old.DuringBattle != current.DuringBattle) vars.Uhara.Log("[FFRS] DuringBattle: " + old.DuringBattle + " -> " + current.DuringBattle);
    if (old.BtlUnitCount != current.BtlUnitCount) vars.Uhara.Log("[FFRS] BtlUnitCount: " + old.BtlUnitCount + " -> " + current.BtlUnitCount);
    // if (old.ScreenFade != current.ScreenFade) vars.Uhara.Log("[FFRS] ScreenFade: " + old.ScreenFade + " -> " + current.ScreenFade);
    if (old.Money != current.Money) vars.Uhara.Log("[FFRS] Money: " + old.Money + " -> " + current.Money);

    // ---- Encounter state ----
    if (old.World != current.World || (!old.DuringBattle && current.DuringBattle))
    {
        vars.encounterKey = "";
        vars.victoryConfirmed = false;
        vars.finalBossZeroHp = false;
        vars.finalBossFlash = false;
        vars.lastRoster = "";
    }

    if (current.DuringBattle)
    {
        if (current.Task == "CPP_BtlTaskWin")
        {
            if (!vars.victoryConfirmed) vars.Uhara.Log("[FFRS] Battle win task seen");
            vars.victoryConfirmed = true;
        }
        else if (current.Task == "CPP_BtlTaskLose")
        {
            vars.victoryConfirmed = false;
        }

        // Enemy roster: relation 2 only
        int unitCount = current.BtlUnitCount;
        if (unitCount > 0 && unitCount <= 128 && current.BtlManager != IntPtr.Zero)
        {
            string matchedKey = "";
            bool finalBossZeroHp = false;
            string roster = "";
            int enemyIndex = 0;
            for (int i = 0; i < unitCount; i++)
            {
                IntPtr unitParam = vars.Resolver.Read<IntPtr>(current.BtlManager + 0x48, 0x28, i * 8, 0x838); // UCPP_BtlUnitParameter* for this unit
                if (vars.Resolver.Read<byte>(unitParam + 0x3D8) != 2) continue; // EeRelation: 1 Friendlies, 2 Enemies
                int unitId = vars.Resolver.Read<int>(unitParam + 0xD0); // FUNIT_PARAMETER.ID - used as the settings/split key
                int hp = vars.Resolver.Read<int>(unitParam + 0x434); // current/display HP (updates on hit); final boss flash only counts at 0
                if (enemyIndex > 0) roster += "\n";
                roster += "[" + enemyIndex + "] id=" + unitId + " hp=" + hp;
                enemyIndex++;

                string splitKey = unitId.ToString(); // settings keys are unit IDs so matching is language-independent
                if (unitId == 424) splitKey = "CDPhase1"; // custom split keys instead of raw unit IDs
                else if (unitId == 425) splitKey = "CDPhase2";
                else if (unitId == 2068) splitKey = "SolFinalBoss";
                if (vars.encounterKey == "" && matchedKey == "" && settings.ContainsKey(splitKey) 
                    && settings[splitKey] && !vars.CompletedSplits.Contains(splitKey))
                {
                    matchedKey = splitKey;
                }
                if (splitKey == "SolFinalBoss" && hp <= 0 && (vars.encounterKey == "SolFinalBoss" || matchedKey == "SolFinalBoss")) finalBossZeroHp = true;
            }

            if (roster != vars.lastRoster)
            {
                vars.lastRoster = roster;
                if (roster != "") vars.Uhara.Log("[FFRS] Units:\n" + roster);
            }

            if (matchedKey != "")
            {
                vars.encounterKey = matchedKey;
                vars.victoryConfirmed = false;
                vars.finalBossZeroHp = false;
                vars.finalBossFlash = false;
                vars.Uhara.Log("[FFRS] Encounter armed: " + matchedKey);
            }

            if (finalBossZeroHp)
            {
                if (!vars.finalBossZeroHp) vars.Uhara.Log("[FFRS] Sol final boss HP depleted");
                vars.finalBossZeroHp = true;
            }

            if (vars.encounterKey == "SolFinalBoss" && vars.finalBossZeroHp && vars.Resolver.CheckFlag("SolFinalBossFlash")) vars.finalBossFlash = true;
        }
    }
    else if (old.DuringBattle)
    {
        vars.lastRoster = "";
        if (vars.encounterKey == "" || !vars.victoryConfirmed)
        {
            if (vars.encounterKey != "") vars.Uhara.Log("[FFRS] Encounter ended without victory: " + vars.encounterKey);
            vars.encounterKey = "";
            vars.victoryConfirmed = false;
            vars.finalBossZeroHp = false;
            vars.finalBossFlash = false;
        }
    }
}

split
{
    if (old.World == "Com_00Com_46_PL" && current.World == "Event_00Eve_87_PL" &&
        settings["IronGiant"] && !vars.CompletedSplits.Contains("IronGiant"))
    {
        vars.Uhara.Log("[FFRS] Iron Giant map transition split");
        vars.CompletedSplits.Add("IronGiant");
        return true;
    }

    if (old.Movie != null && old.Movie != current.Movie && current.Movie == "MV_C06_626_01" &&
        settings["Lasswell"] && !vars.CompletedSplits.Contains("Lasswell"))
    {
        vars.Uhara.Log("[FFRS] Lasswell movie split");
        vars.CompletedSplits.Add("Lasswell");
        return true;
    }

    // TalkEventSequence is unique; We can track a lot of things with this: unique encounters, item pickups, quest completion etc. etc. 
    // old is null on the first tick, so a script reload mid-sequence cannot false split.
    if (old.TalkEventSequence != null &&
        current.TalkEventSequence != null &&
        old.TalkEventSequence != current.TalkEventSequence)
    {
        string sequenceKey;
    
        if (vars.TalkSequenceMappings.TryGetValue(current.TalkEventSequence, out sequenceKey) &&
            settings[sequenceKey] &&
            !vars.CompletedSplits.Contains(sequenceKey))
        {
            vars.Uhara.Log("[FFRS] TalkEvent sequence split: " + sequenceKey);
            vars.CompletedSplits.Add(sequenceKey);
            return true;
        }
    }

    if (vars.encounterKey == "SolFinalBoss" && vars.finalBossZeroHp && vars.finalBossFlash)
    {
        vars.encounterKey = "";
        vars.victoryConfirmed = false;
        vars.finalBossZeroHp = false;
        vars.finalBossFlash = false;
        if (settings["SolFinalBoss"] && !vars.CompletedSplits.Contains("SolFinalBoss"))
        {
            vars.Uhara.Log("[FFRS] Sol final boss death flash split");
            vars.CompletedSplits.Add("SolFinalBoss");
            return true;
        }
    }

    bool battleEnded = old.DuringBattle && !current.DuringBattle;
    if (battleEnded && !string.IsNullOrEmpty(vars.encounterKey) && vars.victoryConfirmed)
    {
        string key = vars.encounterKey;
        vars.encounterKey = "";
        vars.victoryConfirmed = false;
        vars.finalBossZeroHp = false;
        vars.finalBossFlash = false;
        if (settings[key] && !vars.CompletedSplits.Contains(key))
        {
            vars.Uhara.Log("[FFRS] Encounter victory: " + key);
            vars.CompletedSplits.Add(key);
            return true;
        }
    }
}

isLoading
{
    return current.ScreenFade >= 0.999f && !vars.innFade;
}
