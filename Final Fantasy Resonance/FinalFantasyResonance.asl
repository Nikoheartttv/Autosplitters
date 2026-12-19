// Final Fantasy: Resonance Autosplitter by Nikoheart
// Original findings and start to the autosplitter by lyra_ven / RomanJ55
// Complete rewrite and expansion by Nikoheart

state("FFRS-Win64-Shipping"){}

startup
{
    Assembly.Load(File.ReadAllBytes("Components/uhara10")).CreateInstance("Main");
    vars.Uhara.AlertLoadless();
    vars.Uhara.Settings.CreateFromXml("Components/FinalFantasyResonance.Splits.xml");
    vars.CompletedSplits = new HashSet<string>();
    vars.encounterKey = "";
    vars.victoryConfirmed = false;
    vars.lastRoster = "";
    vars.innFade = false;
}

init
{
    vars.Utils = vars.Uhara.CreateTool("UnrealEngine", "Utils");
    vars.Events = vars.Uhara.CreateTool("UnrealEngine", "Events");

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

    // GameInstance state via GEngine + 0x1248: pawn (watcher); subsystems resolved by class name in update
    vars.Resolver.Watch<IntPtr>("GIPtr", vars.Utils.GEngine, 0x1248);
    vars.Resolver.Watch<uint>("PawnFName", vars.Utils.GEngine, 0x1248, 0x38, 0x0, 0x30, 0x2E8, 0x18);
    current.Pawn = "";
    current.Movie = "";
    current.Task = "";
    current.TalkEvent = "";
    current.TalkEventSequence = "";
    current.Loading = false;

    // World subsystem pointers (cached per UWorld) and state read from them in update
    current.WorldPtr = IntPtr.Zero;
    current.MainMenuSubsystem = IntPtr.Zero;
    current.MapManager = IntPtr.Zero;
    current.UIBattleSubsystem = IntPtr.Zero;
    current.BtlManager = IntPtr.Zero;
    // GameInstance subsystem pointers (cached per UGameInstance)
    current.GIPtr = IntPtr.Zero;
    current.MovieSubsystem = IntPtr.Zero;
    current.TalkEventSubsystem = IntPtr.Zero;
    current.TaskManager = IntPtr.Zero;
    current.GameWidgetManager = IntPtr.Zero;
    current.FadeManager = IntPtr.Zero;
    current.ScreenFade = 0f;
    current.SaveDataManager = IntPtr.Zero;
    current.Money = 0;
    current.IsMenuTransitioning = false;
    current.EncounterMovie = false;
    current.EncounterFadeOut = false;
    current.DuringBattle = false;
    current.BtlPhase = 0;
    current.BattleResultWidget = IntPtr.Zero;
    current.BtlUnitManager = IntPtr.Zero;
    current.BtlDelegateCount = 0;
    current.BtlUnitCount = 0;
}

onStart
{
    vars.CompletedSplits.Clear();
    vars.encounterKey = "";
    vars.victoryConfirmed = false;
    vars.lastRoster = "";
    vars.innFade = false;
    timer.IsGameTimePaused = true;
}

start
{
    return old.World == "MUCHA_Title" && current.World == "Com_00Com_45_PL";
}

update
{
    vars.Uhara.Update();

    var world = vars.Utils.FNameToString(current.GWorldName);
    if (!string.IsNullOrEmpty(world) && world != "None") current.World = world;
    if (old.World != current.World) vars.Uhara.Log("[FFRS] World: " + old.World + " -> " + current.World);
    var pawn = vars.Utils.FNameToString(current.PawnFName);
    if (!string.IsNullOrEmpty(pawn) && pawn != "None") current.Pawn = pawn;
    if (old.Pawn != current.Pawn) vars.Uhara.Log("[FFRS] Pawn: " + old.Pawn + " -> " + current.Pawn);

    // Resolve world/GameInstance subsystems by class name when their pointers change
    if (old.WorldPtr != current.WorldPtr)
    {
        current.MainMenuSubsystem = vars.FindWorldSubsystem(current.WorldPtr, "CPP_MainMenuSubsystem");
        current.MapManager = vars.FindWorldSubsystem(current.WorldPtr, "CPP_MapManager");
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

    // Read state from resolved subsystems (loading, movie, task, talk event/sequence)
    current.Loading = vars.Resolver.Read<bool>(current.GameWidgetManager + 0xA0, 0x38);
    var movie = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.MovieSubsystem + 0x30, 0x370, 0xF0, 0x18));
    current.Movie = (string.IsNullOrEmpty(movie) || movie == "None") ? "" : movie;
    var task = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.TaskManager + 0x38, 0x18));
    current.Task = (string.IsNullOrEmpty(task) || task == "None") ? "" : task;
    var talkEvent = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.TalkEventSubsystem + 0x58, 0x30, 0x38, 0x10, 0x18));
    current.TalkEvent = (string.IsNullOrEmpty(talkEvent) || talkEvent == "None") ? "" : talkEvent;
    var talkSequence = vars.Utils.FNameToString(vars.Resolver.Read<uint>(current.TalkEventSubsystem + 0x58, 0x30, 0x38, 0x2E0, 0x2F0, 0x18));
    current.TalkEventSequence = (string.IsNullOrEmpty(talkSequence) || talkSequence == "None") ? "" : talkSequence;

    // Map transition / encounter fade state
    current.IsMenuTransitioning = vars.Resolver.Read<bool>(current.MainMenuSubsystem + 0x100); // bIsTransitioning
    current.EncounterMovie = vars.Resolver.Read<bool>(current.MapManager + 0x2FE); // IsEncountIsMovie
    current.EncounterFadeOut = vars.Resolver.Read<bool>(current.MapManager + 0x2FF); // IsEncountIsFadeOut

    // Battle UI state
    current.DuringBattle = vars.Resolver.Read<bool>(current.UIBattleSubsystem + 0x80); // bDuringBattle
    current.BtlPhase = vars.Resolver.Read<byte>(current.UIBattleSubsystem + 0x50); // BtlPhaseType
    current.BattleResultWidget = vars.Resolver.Read<IntPtr>(current.UIBattleSubsystem + 0x48); // ResultWidget

    // Battle unit list state
    current.BtlUnitManager = vars.Resolver.Read<IntPtr>(current.BtlManager + 0x48); // m_pUnitManager
    current.BtlDelegateCount = vars.Resolver.Read<int>(current.BtlManager + 0x80); // delegate count
    current.BtlUnitCount = vars.Resolver.Read<int>(current.BtlUnitManager + 0x30); // m_UnitList count

    // Screen fade from CPP_FadeManager -> m_FadeScreens[0] (1 = fully black, 0 = faded in)
    IntPtr fadeScreens = vars.Resolver.Read<IntPtr>(current.FadeManager + 0x30);
    int fadeScreenCount = vars.Resolver.Read<int>(current.FadeManager + 0x38);
    IntPtr fadeScreen = fadeScreenCount > 0 ? vars.Resolver.Read<IntPtr>(fadeScreens) : IntPtr.Zero;
    current.ScreenFade = vars.Resolver.Read<float>(fadeScreen + 0xC8);

    // Money from CPP_MuchaSaveDataManager -> m_pGameSaveData -> FSaveData_Player.currentMoney
    IntPtr gameSaveData = vars.Resolver.Read<IntPtr>(current.SaveDataManager + 0x60);
    current.Money = vars.Resolver.Read<int>(gameSaveData + 0x28);

    // Inn rest fades to black but is not a load; spending 100 marks the fade, clearing once it starts fading back in
    if (old.Money - current.Money == 100) vars.innFade = true;
    else if (vars.innFade && current.ScreenFade < old.ScreenFade) vars.innFade = false;

    // Log state changes
    if (old.Movie != current.Movie) vars.Uhara.Log("[FFRS] Movie: " + old.Movie + " -> " + current.Movie);
    if (old.Task != current.Task) vars.Uhara.Log("[FFRS] Task: " + old.Task + " -> " + current.Task);
    if (old.TalkEvent != current.TalkEvent) vars.Uhara.Log("[FFRS] TalkEvent: " + old.TalkEvent + " -> " + current.TalkEvent);
    if (old.TalkEventSequence != current.TalkEventSequence) vars.Uhara.Log("[FFRS] TalkEventSequence: " + old.TalkEventSequence + " -> " + current.TalkEventSequence);
    if (old.Loading != current.Loading) vars.Uhara.Log("[FFRS] Loading: " + old.Loading + " -> " + current.Loading);
    if (old.IsMenuTransitioning != current.IsMenuTransitioning) vars.Uhara.Log("[FFRS] MenuTransitioning: " + old.IsMenuTransitioning + " -> " + current.IsMenuTransitioning);
    if (old.EncounterMovie != current.EncounterMovie) vars.Uhara.Log("[FFRS] EncounterMovie: " + old.EncounterMovie + " -> " + current.EncounterMovie);
    if (old.EncounterFadeOut != current.EncounterFadeOut) vars.Uhara.Log("[FFRS] EncounterFadeOut: " + old.EncounterFadeOut + " -> " + current.EncounterFadeOut);
    if (old.DuringBattle != current.DuringBattle) vars.Uhara.Log("[FFRS] DuringBattle: " + old.DuringBattle + " -> " + current.DuringBattle);
    if (old.BtlPhase != current.BtlPhase) vars.Uhara.Log("[FFRS] BtlPhase: " + old.BtlPhase + " -> " + current.BtlPhase);
    if (old.BattleResultWidget == IntPtr.Zero && current.BattleResultWidget != IntPtr.Zero) vars.Uhara.Log("[FFRS] BattleResultWidget: 0x" + current.BattleResultWidget.ToString("X"));
    if (old.BattleResultWidget != IntPtr.Zero && current.BattleResultWidget == IntPtr.Zero) vars.Uhara.Log("[FFRS] BattleResultWidget: null");
    if (old.BtlUnitManager == IntPtr.Zero && current.BtlUnitManager != IntPtr.Zero) vars.Uhara.Log("[FFRS] BtlUnitManager: 0x" + current.BtlUnitManager.ToString("X"));
    if (old.BtlUnitManager != IntPtr.Zero && current.BtlUnitManager == IntPtr.Zero) vars.Uhara.Log("[FFRS] BtlUnitManager: null");
    if (old.BtlDelegateCount != current.BtlDelegateCount) vars.Uhara.Log("[FFRS] BtlDelegateCount: " + old.BtlDelegateCount + " -> " + current.BtlDelegateCount);
    if (old.BtlUnitCount != current.BtlUnitCount) vars.Uhara.Log("[FFRS] BtlUnitCount: " + old.BtlUnitCount + " -> " + current.BtlUnitCount);
    if (old.ScreenFade != current.ScreenFade) vars.Uhara.Log("[FFRS] ScreenFade: " + old.ScreenFade + " -> " + current.ScreenFade);
    if (old.Money != current.Money) vars.Uhara.Log("[FFRS] Money: " + old.Money + " -> " + current.Money);

    // ---- Encounter state ----
    if (old.World != current.World || (!old.DuringBattle && current.DuringBattle))
    {
        vars.encounterKey = "";
        vars.victoryConfirmed = false;
        vars.lastRoster = "";
    }

    if (current.DuringBattle)
    {
        if (current.Task == "CPP_BtlTaskWin")
        {
            if (!vars.victoryConfirmed) vars.Uhara.Log("[FFRS] Battle win task seen.");
            vars.victoryConfirmed = true;
        }
        else if (current.Task == "CPP_BtlTaskLose")
        {
            vars.victoryConfirmed = false;
        }

        // Enemy roster: relation 2 only; current HP param+0x434, max HP from UI view-model map
        int unitCount = current.BtlUnitCount;
        if (unitCount > 0 && unitCount <= 128 && current.BtlManager != IntPtr.Zero)
        {
            string matchedKey = "";
            string roster = "";
            int enemyIndex = 0;
            IntPtr uiUnitManager = vars.Resolver.Read<IntPtr>(current.UIBattleSubsystem + 0x78); // LOGGING ONLY - CPP_UI_BtlUnitManager
            IntPtr viewModelMapEntries = vars.Resolver.Read<IntPtr>(uiUnitManager + 0x28); // LOGGING ONLY - UnitParamVMMap entries (0x18 bytes each; unit view-model pointer at +0x08)
            int viewModelMapCount = vars.Resolver.Read<int>(uiUnitManager + 0x30); // LOGGING ONLY - number of unit view-models in the battle (includes friendlies)
            for (int i = 0; i < unitCount; i++)
            {
                IntPtr unitParam = vars.Resolver.Read<IntPtr>(current.BtlManager + 0x48, 0x28, i * 8, 0x838); // UCPP_BtlUnitParameter* for this unit
                byte relation = vars.Resolver.Read<byte>(unitParam + 0x3D8); // EeRelation: 1 Friendlies, 2 Enemies
                if (relation != 2) continue;
                int unitId = vars.Resolver.Read<int>(unitParam + 0xD0); // FUNIT_PARAMETER.ID - used as the settings/split key
                // LOGGING ONLY - isBoss is informative; splitting matches on unitId
                bool isBoss = vars.Resolver.Read<byte>(unitParam + 0x218) != 0; // FUNIT_PARAMETER.IsBoss
                int hp = vars.Resolver.Read<int>(unitParam + 0x434); // LOGGING ONLY - current/display HP (updates on hit)
                int maxHp = 0; // LOGGING ONLY - from UI view-model MaxPoint
                for (int v = 0; v < viewModelMapCount && v < 64; v++)
                {
                    IntPtr unitViewModel = vars.Resolver.Read<IntPtr>(viewModelMapEntries + v * 0x18 + 0x08);
                    if (unitViewModel != IntPtr.Zero && vars.Resolver.Read<IntPtr>(unitViewModel + 0x1A0) == unitParam)
                    {
                        IntPtr hitPointViewModel = vars.Resolver.Read<IntPtr>(unitViewModel + 0x90);
                        if (hitPointViewModel != IntPtr.Zero) maxHp = vars.Resolver.Read<int>(hitPointViewModel + 0xBC);
                        break;
                    }
                }
                // LOGGING ONLY - UnitName FText (+0x288) -> TextData (+0x18) -> history (+0x30) -> FString (+0x08 data/+0x10 len)
                string unitName = "";
                IntPtr namePtr = vars.Resolver.Read<IntPtr>(unitParam + 0x288, 0x18, 0x30, 0x08);
                int len = vars.Resolver.Read<int>(unitParam + 0x288, 0x18, 0x30, 0x10);
                if (namePtr != IntPtr.Zero && len > 1 && len <= 64) unitName = (vars.Resolver.ReadString(len * 2, ReadStringType.UTF16, namePtr) ?? "").TrimEnd('\0');
                if (enemyIndex > 0) roster += "\n";
                roster += "[" + enemyIndex + "] id=" + unitId + " boss=" + (isBoss ? "true" : "false") + " hp=" + hp + "/" + maxHp + " name=" + unitName;
                enemyIndex++;

                string splitKey = unitId.ToString(); // settings keys are unit IDs so matching is language-independent
                if (vars.encounterKey == "" && matchedKey == "" && settings.ContainsKey(splitKey) 
                    && settings[splitKey] && !vars.CompletedSplits.Contains(splitKey))
                {
                    matchedKey = splitKey;
                }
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
                vars.Uhara.Log("[FFRS] Encounter armed: " + matchedKey);
            }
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
        }
    }
}

split
{
    if (old.World == "Com_00Com_46_PL" && current.World == "Event_00Eve_87_PL" &&
        settings["IronGiant"] && !vars.CompletedSplits.Contains("IronGiant"))
    {
        vars.Uhara.Log("[FFRS] Iron Giant map transition split.");
        vars.CompletedSplits.Add("IronGiant");
        return true;
    }

    bool battleEnded = old.DuringBattle && !current.DuringBattle;
    if (battleEnded && !string.IsNullOrEmpty(vars.encounterKey) && vars.victoryConfirmed)
    {
        string key = vars.encounterKey;
        vars.encounterKey = "";
        vars.victoryConfirmed = false;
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

exit
{
    timer.IsGameTimePaused = true;
}

shutdown
{
    timer.IsGameTimePaused = true;
}