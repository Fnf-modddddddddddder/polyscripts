-- =========================================================
-- POLYSCRIPT: INFINITY UI KEY GATE + OUROBOROS MAIN HUB
-- (Jnkie SDK Verification)
-- =========================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer

-- =========================================================
-- CONFIGURATION (MATCHES YOUR JNKIE DASHBOARD)
-- =========================================================
local CONFIG = {
    JNKIE_PROVIDER   = "PolyScripts",  -- provider name
    JNKIE_SERVICE    = "Key system",   -- service name from Services page
    JNKIE_IDENTIFIER = "1248202",      -- your account ID (try "123532" if needed)
    DISCORD_INVITE   = "https://discord.gg/R9fZKdyxVd",
    SDK_URL          = "https://jnkie.com/sdk/library.lua",
    OUROBOROS_URL    = "https://raw.githubusercontent.com/sixfourshi/Games/refs/heads/main/fip?cb=" .. tostring(os.time()),
}

-- =========================================================
-- 0. JNKIE ERROR TRANSLATOR
-- =========================================================
local JUNKIE_ERRORS = {
    KEY_INVALID       = "The key is invalid.",
    KEY_EXPIRED       = "This key has expired.",
    HWID_BANNED       = "This device is banned.",
    SERVICE_NOT_FOUND = "Service not found. Check provider/service/identifier.",
    SERVICE_MISMATCH  = "This key belongs to a different service.",
    PREMIUM_REQUIRED  = "A premium key is required.",
    RATE_LIMITED      = "Too many requests. Wait a few minutes.",
}

local function getErrorMessage(result)
    if type(result) ~= "table" then
        return tostring(result or "Unknown error")
    end
    local code = result.error or result.message or "UNKNOWN"
    return JUNKIE_ERRORS[code] or tostring(code)
end

-- =========================================================
-- 1. LOAD JNKIE SDK
-- =========================================================
local function fetchSDK()
    local ok, src = pcall(function()
        return game:HttpGet(CONFIG.SDK_URL, true)
    end)
    if ok and type(src) == "string" and #src > 100 then
        return src
    end

    local http_req = request or http_request or (syn and syn.request) or (http and http.request)
    if http_req then
        local reqOk, res = pcall(function()
            return http_req({
                Url = CONFIG.SDK_URL,
                Method = "GET",
                Headers = { ["User-Agent"] = "Roblox/WinInet" }
            })
        end)
        if reqOk and res and res.Body and #res.Body > 100 then
            return res.Body
        end
    end
    return nil
end

local sdkSource = fetchSDK()
if not sdkSource then
    warn("[PolyScript] Failed to fetch Jnkie SDK from " .. CONFIG.SDK_URL)
    return
end

local sdkChunk, compileErr = loadstring(sdkSource)
if not sdkChunk then
    warn("[PolyScript] SDK compile error:", compileErr)
    return
end

local sdkOk, Junkie = pcall(sdkChunk)
if not sdkOk or type(Junkie) ~= "table" then
    warn("[PolyScript] SDK load error:", Junkie)
    return
end

Junkie.provider   = CONFIG.JNKIE_PROVIDER
Junkie.service    = CONFIG.JNKIE_SERVICE
Junkie.identifier = CONFIG.JNKIE_IDENTIFIER

-- =========================================================
-- FORWARD DECLARE HUB LOADER
-- =========================================================
local LoadMainHub

-- =========================================================
-- 2. INFINITY UI (KEY SYSTEM)
-- =========================================================
getgenv().LiquidGlassSkipIntro = true
local InfinityUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/WithKevinDev/InfinityUI/main/dist/LiquidGlass.lua"))()

InfinityUI:SetConfigFolder("PolyScript")

local AuthWindow = InfinityUI:CreateWindow({
    Title = "PolyScript",
    Subtitle = "Authentication",
    Icon = "lock",
    Accent = "#5E5CE6",
})

local AuthTab = AuthWindow:AddTab({ Title = "Login", Icon = "key" })
local AuthSection = AuthTab:AddSection("Key System")

local CurrentKey = ""

AuthSection:AddInput({
    Title = "Enter Key",
    Placeholder = "Poly-XXXX-XXXX-XXXX",
    Callback = function(Value)
        CurrentKey = Value
    end
})

AuthSection:AddButton({
    Title = "Verify Key",
    Icon = "check-circle",
    Callback = function()
        if CurrentKey == "" or CurrentKey == nil then
            InfinityUI:Notify({ Title = "Error", Content = "Please enter a key!", Type = "Error" })
            return
        end

        InfinityUI:Notify({ Title = "Checking", Content = "Verifying with Jnkie...", Type = "Info" })

        local ok, result = pcall(function()
            return Junkie.check_key(CurrentKey)
        end)

        print("[PolyScript] check_key ok:", ok)
        print("[PolyScript] result:", result)

        if ok and type(result) == "table" and result.valid == true then
            getgenv().SCRIPT_KEY = (result.message == "KEYLESS") and "KEYLESS" or CurrentKey

            InfinityUI:Notify({ Title = "Success", Content = "Key verified! Loading hub...", Type = "Success" })
            task.wait(0.8)

            pcall(function() AuthWindow:Destroy() end)
            LoadMainHub()
        else
            local reason = getErrorMessage(result)
            InfinityUI:Notify({ Title = "Invalid Key", Content = reason, Type = "Error" })
        end
    end
})

AuthSection:AddButton({
    Title = "Get Key (Discord)",
    Icon = "external-link",
    Callback = function()
        setclipboard(CONFIG.DISCORD_INVITE)
        InfinityUI:Notify({ Title = "Copied", Content = "Discord invite copied!", Type = "Success" })
    end
})

-- =========================================================
-- 3. OUROBOROS UI (MAIN HUB)
-- =========================================================
local function LoadOuroboros()
    local ok, result = pcall(function()
        local chunk, err = loadstring(game:HttpGet(CONFIG.OUROBOROS_URL))
        if type(chunk) ~= "function" then error("compile: " .. tostring(err), 0) end
        local lib = chunk()
        if type(lib) ~= "table" then error("not a table", 0) end
        return lib
    end)
    if not ok then
        warn("[PolyScript] Ouroboros failed:", result)
        return nil
    end
    return result
end

LoadMainHub = function()
    local Library = LoadOuroboros()
    if not Library then return end

    Library:SetDefaultTheme("Rose")

    local SCRIPT_NAME = "PolyScript"
    local SCRIPT_VERSION = "v1.0"

    local Window = Library:CreateWindow({
        Name = SCRIPT_NAME,
        LoadingSubtitle = SCRIPT_VERSION,
        ToggleUIKeybind = "RightControl",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "PolyScript",
            FileName = "default",
        },
        ToggleButton = { Platform = "Mobile" },
        Home = {
            Title = "Welcome to " .. SCRIPT_NAME .. "!",
            Tier = SCRIPT_VERSION,
            Discord = CONFIG.DISCORD_INVITE,
            Website = "https://jnkie.com",
            Stats = { "Players", "Session", "FPS", "Ping" },
        },
    })

    local MainTab = Window:CreateTab({ Name = "Main", Icon = "house" })
    local VisualsTab = Window:CreateTab({ Name = "Visuals", Icon = "eye" })
    local ScriptsTab = Window:CreateTab({ Name = "Scripts", Icon = "code" })
    local SettingsTab = Window:CreateTab({ Name = "Settings", Icon = "settings" })

    -- MAIN
    local PlayerGroup = MainTab:AddLeftGroupbox({ Name = "Player Mods", Icon = "user" })

    PlayerGroup:CreateSlider({
        Name = "Walk Speed",
        Range = { 16, 250 },
        Increment = 1,
        CurrentValue = 16,
        Flag = "WalkSpeed",
        Callback = function(v)
            local c = LP.Character
            if c and c:FindFirstChildOfClass("Humanoid") then
                c:FindFirstChildOfClass("Humanoid").WalkSpeed = v
            end
        end,
    })

    PlayerGroup:CreateSlider({
        Name = "Jump Power",
        Range = { 50, 250 },
        Increment = 1,
        CurrentValue = 50,
        Flag = "JumpPower",
        Callback = function(v)
            local c = LP.Character
            if c and c:FindFirstChildOfClass("Humanoid") then
                c:FindFirstChildOfClass("Humanoid").UseJumpPower = true
                c:FindFirstChildOfClass("Humanoid").JumpPower = v
            end
        end,
    })

    PlayerGroup:CreateToggle({
        Name = "Infinite Jump",
        CurrentValue = false,
        Flag = "InfJump",
        Callback = function(on)
            if on then
                getgenv().PolyJumpConn = UserInputService.JumpRequest:Connect(function()
                    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
                end)
            else
                if getgenv().PolyJumpConn then
                    getgenv().PolyJumpConn:Disconnect()
                    getgenv().PolyJumpConn = nil
                end
            end
        end,
    })

    local MoveGroup = MainTab:AddRightGroupbox({ Name = "Movement", Icon = "move" })

    MoveGroup:CreateToggle({
        Name = "Noclip",
        CurrentValue = false,
        Flag = "Noclip",
        Callback = function(on)
            if on then
                getgenv().PolyNoclipConn = RunService.Stepped:Connect(function()
                    local c = LP.Character
                    if c then
                        for _, p in ipairs(c:GetDescendants()) do
                            if p:IsA("BasePart") and p.CanCollide then
                                p.CanCollide = false
                            end
                        end
                    end
                end)
            else
                if getgenv().PolyNoclipConn then
                    getgenv().PolyNoclipConn:Disconnect()
                    getgenv().PolyNoclipConn = nil
                end
            end
        end,
    })

    MoveGroup:CreateButton({
        Name = "Reset Character",
        Callback = function()
            local c = LP.Character
            if c and c:FindFirstChildOfClass("Humanoid") then
                c:FindFirstChildOfClass("Humanoid").Health = 0
            end
        end,
    })

    -- VISUALS
    local EnvGroup = VisualsTab:AddLeftGroupbox({ Name = "Environment", Icon = "sun" })

    EnvGroup:CreateToggle({
        Name = "Fullbright",
        CurrentValue = false,
        Flag = "Fullbright",
        Callback = function(on)
            if on then
                Lighting.Ambient = Color3.fromRGB(178, 178, 178)
                Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
                Lighting.Brightness = 2
            else
                Lighting.Ambient = Color3.fromRGB(70, 70, 70)
                Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
                Lighting.Brightness = 1
            end
        end,
    })

    EnvGroup:CreateToggle({
        Name = "Remove Fog",
        CurrentValue = false,
        Flag = "NoFog",
        Callback = function(on)
            if on then
                Lighting.FogEnd = 100000
            else
                Lighting.FogEnd = 1000
            end
        end,
    })

    local EspGroup = VisualsTab:AddRightGroupbox({ Name = "ESP Settings", Icon = "radar" })

    EspGroup:CreateToggle({
        Name = "Player ESP",
        CurrentValue = false,
        Flag = "PlayerESP",
        Callback = function(v)
            print("[PolyScript] ESP:", v)
        end,
    })

    EspGroup:CreateDropdown({
        Name = "ESP Style",
        Options = { "Normal Box", "Corner Box", "Filled Box" },
        CurrentOption = "Normal Box",
        AllowNone = false,
        Flag = "ESPBoxStyle",
        Callback = function(option) end,
    })

    -- SCRIPTS
    local GameGroup = ScriptsTab:AddLeftGroupbox({ Name = "Supported Games", Icon = "gamepad-2" })

    GameGroup:CreateButton({
        Name = "Load Blox Fruits",
        Callback = function()
            Library:Notify({ Title = "PolyScript", Content = "Loading Blox Fruits...", Type = "Info", Duration = 3 })
        end,
    })

    GameGroup:CreateButton({
        Name = "Load Arsenal",
        Callback = function()
            Library:Notify({ Title = "PolyScript", Content = "Loading Arsenal...", Type = "Info", Duration = 3 })
        end,
    })

    GameGroup:CreateButton({
        Name = "Load Universal Admin",
        Callback = function()
            Library:Notify({ Title = "PolyScript", Content = "Loading Admin...", Type = "Info", Duration = 3 })
        end,
    })

    -- SETTINGS
    local MenuGroup = SettingsTab:AddLeftGroupbox({ Name = "Menu", Icon = "monitor" })

    MenuGroup:CreateKeybind({
        Name = "Toggle UI",
        CurrentKeybind = "RightControl",
        Flag = "ToggleUIKey",
        Callback = function() end,
        OnChanged = function(key)
            Window:SetKeybind(key)
        end,
    })

    MenuGroup:CreateButton({
        Name = "Unload UI",
        Icon = "power",
        Callback = function()
            Library:Confirm({
                Title = "Unload PolyScript?",
                ConfirmText = "Unload",
                Callback = function()
                    Window:Destroy()
                end,
            })
        end,
    })

    SettingsTab:CreateConfigManager({ Name = "Configs", Side = "Left" })
    SettingsTab:CreateThemeManager({ Name = "Themes", Side = "Right" })

    Window:LoadAutoload()

    Library:Notify({
        Title = SCRIPT_NAME,
        Content = "Loaded successfully! Press RightControl to toggle.",
        Type = "Success",
        Duration = 5,
    })
end