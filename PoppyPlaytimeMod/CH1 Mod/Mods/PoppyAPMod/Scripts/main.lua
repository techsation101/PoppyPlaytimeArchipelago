local UEHelpers = require("UEHelpers")

PowerRoomPuzzle = 0
PowerCube = 0
Red = 0
VentPuzzle = 0

-------------------------------------------------------------------
--#region 1. FILE LOGGING FUNCTION
-------------------------------------------------------------------
local loggedEvents = {}

function LogEvent(eventName)
    if loggedEvents[eventName] then return end
    loggedEvents[eventName] = true

    local file = io.open("poppy_events.json", "w")
    if file then
        local jsonString = string.format([[
{
  "latest_event": "%s",
  "timestamp": "%s"
}
]], eventName, os.time())

        file:write(jsonString)
        file:close()
        print("[AP Mod] SUCCESS: Event Logged -> " .. eventName)
    else
        print("[AP Mod] ERROR: Could not write to poppy_events.json")
    end
end
--#endregion
-------------------------------------------------------------------
--#region 2. TAPE PICKUP HOOK
-------------------------------------------------------------------
RegisterHook("/Script/Engine.Actor:K2_DestroyActor", function(self)
    local actor = self:get()
    if actor and actor:IsValid() then
        local fullName = actor:GetFullName()
        if fullName:find("VHS_Tape") or fullName:find("VHS_Security") then
            print("[AP Mod] DESTROYED TAPE FULL NAME: " .. fullName)
            
            -- Only trigger Green Tape if it belongs to the entrance level
            if fullName:find("/Game/Levels/Level_Streaming_Areas/entrance.entrance:PersistentLevel.VHS_SecurityBP5") then
                LogEvent("Pickup Green Tape First Room Ch 1")
            end
            if fullName:find("/Game/Levels/PP_FinalLevel.PP_FinalLevel:PersistentLevel.VHS_BP2") then
                LogEvent("Pickup Blue Tape Grabpack Room Ch 1")
            end
            if fullName:find("/Game/Levels/Level_Streaming_Areas/storage.storage:PersistentLevel.VHS_SecurityBP2_2") then
                LogEvent("Pickup Orange Tape Factory Room Ch 1")
            end
            if fullName:find("/Game/Levels/Level_Streaming_Areas/machine_room2.machine_room2:PersistentLevel.VHS_SecurityBP3_5") then
                LogEvent("Pickup Pink Tape Make a Friend Room Ch 1")
            end
            if fullName:find("/Game/Levels/Level_Streaming_Areas/large_catwalk_room1.large_catwalk_room1:PersistentLevel.VHS_SecurityBP4_8") then
                LogEvent("Pickup Gray Tape Catwalks Ch 1")
            end
        end
    end
end)
--#endregion
-------------------------------------------------------------------
--#region 3. STRICT VCR INTERACTION HOOKS
-------------------------------------------------------------------
local function CheckVCRInteraction(comp)
    if not comp or not comp:IsValid() then return end
    pcall(function()
        local owner = comp:GetOwner()
        if owner and owner:IsValid() then
            local ownerName = owner:GetFullName()
            print("[AP Mod] Object Change Detected: " .. ownerName)
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/entrance.entrance:PersistentLevel.VHSPlayerBP7") then
                LogEvent("Listen to Green Tape First Room Ch 1")
            end
            if ownerName:find("/Game/Levels/PP_FinalLevel.PP_FinalLevel:PersistentLevel.VHSPlayerBP6") then
                LogEvent("Listen to Blue Tape Grabpack Room Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/entrance.entrance:PersistentLevel.GrabPackDoor2") then
                LogEvent("Pickup Grab Pack Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/power_room.power_room:PersistentLevel.SimonSaysRoomKey2_0") then
                LogEvent("Pickup Key Huggy Room Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/power_room.power_room:PersistentLevel.SpotLight58") then
                PowerRoomPuzzle = 1 + PowerRoomPuzzle
                if PowerRoomPuzzle >= 2 then
                    LogEvent("Solve Power Room Puzzle Ch 1")
                end
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/storage.storage:PersistentLevel.ClawStand_2") and PowerCube == 3 then
                LogEvent("Use 4 Power Cube Factory Room Ch 1")
                PowerCube = 1 + PowerCube
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/storage.storage:PersistentLevel.ClawStand_2") and PowerCube == 2 then
                LogEvent("Use 3 Power Cube Factory Room Ch 1")
                PowerCube = 1 + PowerCube
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/storage.storage:PersistentLevel.ClawStand_2") and PowerCube == 1 then
                LogEvent("Use 2 Power Cube Factory Room Ch 1")
                PowerCube = 1 + PowerCube
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/storage.storage:PersistentLevel.ClawStand_2") and PowerCube == 0 then
                LogEvent("Use 1 Power Cube Factory Room Ch 1")
                PowerCube = 1 + PowerCube
            end
            if ownerName:find("/Game/Levels/PP_FinalLevel.PP_FinalLevel:PersistentLevel.clawActivateBP_2") then
                LogEvent("Solve Factory Room Puzzle Ch 1")
                Red = 1 + Red
            end
            if ownerName:find("/Game/Levels/PP_FinalLevel.PP_FinalLevel:PersistentLevel.clawActivateBP_2") and Red == 2 then
                LogEvent("Pickup Grab Pack Red Hand Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/storage.storage:PersistentLevel.VHSPlayerBP3_2") then
                LogEvent("Listen to Orange Tape Factory Room Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/vent_puzzle.vent_puzzle:PersistentLevel.PowerBreakers_BP6") then
                VentPuzzle = 1 + VentPuzzle
                if VentPuzzle >= 5 then
                    LogEvent("Solve Conveyor Belt Room Puzzle Ch 1")
                end
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/machine_room2.machine_room2:PersistentLevel.VHSPlayerBP4_5") then
                LogEvent("Listen to Pink Tape Make a Friend Room Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/machine_room2.machine_room2:PersistentLevel.ToyMachineBP2") then
                LogEvent("Solve Make a Friend Room Puzzle Ch 1")
            end
            if ownerName:find("/Game/Levels/PP_FinalLevel.PP_FinalLevel:PersistentLevel.CatBee_DollBP_C_") then
                LogEvent("Pickup Cat Bee Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/machine_room2.machine_room2:PersistentLevel.ToyScanner2") then
                LogEvent("Deposit Cat Bee Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/large_catwalk_room1.large_catwalk_room1:PersistentLevel.24_High_Velocity_Blood_Spatter_se2kffup_8K_inst_1") then
                LogEvent("Kill Huggy Ch 1")
            end
            if ownerName:find("/Game/Levels/Level_Streaming_Areas/large_catwalk_room1.large_catwalk_room1:PersistentLevel.VHSPlayerBP5_8") then
                LogEvent("Listen to Gray Tape Catwalks Ch 1")
            end
        end
    end)
end

RegisterHook("/Script/Engine.SceneComponent:SetVisibility", function(self, bNewVisibility)
    print("VISIBLEIEIIEIE")
    CheckVCRInteraction(self:get())
end)

RegisterHook("/Script/Engine.SceneComponent:SetHiddenInGame", function(self, NewHidden)
    print("HIDDENABLEIASHGFIOAE")
    CheckVCRInteraction(self:get())
end)

--#endregion
-------------------------------------------------------------------
--#region 4. POSSESSED PAWN & ROOT COMPONENT POSITION READER
-------------------------------------------------------------------
local function GetPossessedPlayerAndLocation()
    local pc = UEHelpers.GetPlayerController()
    if not pc or not pc:IsValid() then
        pc = FindFirstOf("PlayerController")
    end

    if pc and pc:IsValid() then
        local pawn = pc.Pawn
        if not pawn or not pawn:IsValid() then
            pawn = pc.AcknowledgedPawn
        end

        if pawn and pawn:IsValid() then
            -- Read RootComponent.RelativeLocation directly (avoids zeroed struct returns)
            local root = pawn.RootComponent
            if root and root:IsValid() and root.RelativeLocation then
                return pawn, root.RelativeLocation
            end
            return pawn, pawn:K2_GetActorLocation()
        end
    end

    return nil, nil
end

RegisterKeyBind(Key.F6, function()
    local pawn, loc = GetPossessedPlayerAndLocation()
    if not pawn then
        print("[AP Mod] ERROR: PlayerController has no possessed Pawn!")
        return
    end

    print("[AP Mod] Active Pawn: " .. pawn:GetFullName())
    if loc then
        print(string.format("[AP Mod] REAL POSITION -> X: %.2f | Y: %.2f | Z: %.2f", loc.X, loc.Y, loc.Z))
    else
        print("[AP Mod] ERROR: Could not read RootComponent location.")
    end
end)
--#endregion
-------------------------------------------------------------------
--#region 5. SILENT ROOM MONITOR (Stops Once Triggered)
-------------------------------------------------------------------
function CheckRoomCoordinates()

    ExecuteInGameThread(function()
        local pawn, loc = GetPossessedPlayerAndLocation()
        if pawn and loc and (loc.X ~= 0 or loc.Y ~= 0) then
            -- Once we confirm real coordinates via F6, we will lock in the exact boundary
            -- Currently checks if moved significantly away from spawn
            if (loc.Y >= 1755 and loc.Y <= 2676) and (loc.X >= -3872 and loc.X <= -2691) then
                print(string.format("[AP Mod] Entered Train Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Train Room Ch 1")
            end
            if (loc.Y >= -2620 and loc.Y <= -1775) and (loc.X >= -3680 and loc.X <= -2785) then
                print(string.format("[AP Mod] Entered Grabpack Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Grabpack Room Ch 1")
            end
            if (loc.Y >= -180 and loc.Y <= 170) and (loc.X >= -1791 and loc.X <= -1128) then
                print(string.format("[AP Mod] Entered Huggy Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Huggy Room Ch 1")
            end
            if (loc.Y >= -1042 and loc.Y <= -885) and (loc.X >= -1147 and loc.X <= -776) then
                print(string.format("[AP Mod] Entered Power Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Power Room Ch 1")
            end
            if (loc.Y >= -3240 and loc.Y <= -3115) and (loc.X >= -4668 and loc.X <= -3736) then
                print(string.format("[AP Mod] Entered Factory Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Factory Room Ch 1")
            end
            if (loc.Y >= -6453 and loc.Y <= -5800) and (loc.X >= -3419 and loc.X <= -3369) then
                print(string.format("[AP Mod] Entered Conveyor Belt Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Conveyor Belt Room Ch 1")
            end
            if (loc.Y >= -4317 and loc.Y <= -4220) and (loc.X >= -1100 and loc.X <= -904) then
                print(string.format("[AP Mod] Entered Make a Friend Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Make a Friend Room Ch 1")
            end
            if (loc.Y >= -21715 and loc.Y <= -19895) and (loc.X >= 2405 and loc.X <= 2450) then
                print(string.format("[AP Mod] Entered Catwalks at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Catwalks Ch 1")
            end
            if (loc.Y >= -35414 and loc.Y <= -34794) and (loc.X >= 2985 and loc.X <= 3510) then
                print(string.format("[AP Mod] Entered Poppy Room at -> X: %.1f | Y: %.1f | Z: %.1f", loc.X, loc.Y, loc.Z))
                LogEvent("Enter Poppy Room Ch 1")
            end
        end
    end)
    ExecuteWithDelay(1000, CheckRoomCoordinates)
end

ExecuteWithDelay(2000, CheckRoomCoordinates)

print("[AP Mod] Possessed Pawn Coordinate Tracker Loaded! Press F6 in-game.")
--#endregion
-------------------------------------------------------------------