local UEHelpers = require("UEHelpers")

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
]], eventName, os.date("!%Y-%m-%dT%H:%M:%SZ"))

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
        end
    end)
end

RegisterHook("/Script/Engine.SceneComponent:SetVisibility", function(self, bNewVisibility)
    CheckVCRInteraction(self:get())
end)

RegisterHook("/Script/Engine.SceneComponent:SetHiddenInGame", function(self, NewHidden)
    CheckVCRInteraction(self:get())
end)

RegisterHook("/Script/Engine.ActorComponent:Activate", function(self, bReset)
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
    if loggedEvents["Enter Train Room Ch 1"] then return end

    ExecuteInGameThread(function()
        if loggedEvents["Enter Train Room Ch 1"] then return end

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
        end
    end)

    if not loggedEvents["Enter Train Room Ch 1"] then
        ExecuteWithDelay(1000, CheckRoomCoordinates)
    end
end

ExecuteWithDelay(2000, CheckRoomCoordinates)

print("[AP Mod] Possessed Pawn Coordinate Tracker Loaded! Press F6 in-game.")
--#endregion
-------------------------------------------------------------------