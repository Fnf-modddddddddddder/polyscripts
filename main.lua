-- =========================================================
-- POLYSCRIPT: INFINITY UI KEY GATE + OUROBOROS MAIN HUB
-- (Jnkie SDK Verification + Saved Key + Admin & Visual Features)
-- =========================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local LP = Players.LocalPlayer

-- =========================================================
-- CONFIGURATION (MATCHES YOUR JNKIE DASHBOARD)
-- =========================================================
local CONFIG = {
    JNKIE_PROVIDER   = "PolyScripts",
    JNKIE_SERVICE    = "Key system",
    JNKIE_IDENTIFIER = "1248202",
    DISCORD_INVITE   = "https://discord.gg/R9fZKdyxVd",
    SDK_URL          = "https://jnkie.com/sdk/library.lua",
    OUROBOROS_URL    = "https://raw.githubusercontent.com/sixfourshi/Games/refs/heads/main/fip?cb=" .. tostring(os.time()),
}

-- =========================================================
-- SAVED KEY HELPERS
-- =========================================================
local KEY_FOLDER = "PolyScript"
local KEY_FILE   = KEY_FOLDER .. "/saved_key.txt"

local function ensureKeyFolder()
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
            if not isfolder(KEY_FOLDER) then
                makefolder(KEY_FOLDER)
            end
        end
    end)
end

local function saveKey(key)
    if not key or key == "" then return end
    getgenv().PolyScript_SavedKey = key
    ensureKeyFolder()
    pcall(function()
        if type(writefile) == "function" then
            writefile(KEY_FILE, key)
        end
    end)
end

local function loadSavedKey()
    if type(getgenv) == "function" then
        local mem = getgenv().PolyScript_SavedKey
        if type(mem) == "string" and mem ~= "" then
            return mem
        end
    end

    local data = nil
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" then
            if isfile(KEY_FILE) then
                data = readfile(KEY_FILE)
            end
        end
    end)

    if type(data) == "string" then
        data = data:gsub("%s+", "")
        if data ~= "" then
            if type(getgenv) == "function" then
                getgenv().PolyScript_SavedKey = data
            end
            return data
        end
    end
    return nil
end

local function clearSavedKey()
    if type(getgenv) == "function" then
        getgenv().PolyScript_SavedKey = nil
    end
    pcall(function()
        if type(delfile) == "function" and type(isfile) == "function" then
            if isfile(KEY_FILE) then
                delfile(KEY_FILE)
            end
        end
    end)
end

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
-- 2. OUROBOROS MAIN HUB LOADER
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

local function LoadMainHub()
    local Library = LoadOuroboros()
    if not Library then return end

    Library:SetDefaultTheme("Rose")

    local SCRIPT_NAME = "PolyScript"
    local SCRIPT_VERSION = "v1.1"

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
    local AdminTab = Window:CreateTab({ Name = "Admin", Icon = "shield" })
    local VisualsTab = Window:CreateTab({ Name = "Visuals", Icon = "eye" })
    local ScriptsTab = Window:CreateTab({ Name = "Scripts", Icon = "code" })
    local SettingsTab = Window:CreateTab({ Name = "Settings", Icon = "settings" })

    -- =====================================================
    -- STATE + RESPAWN PERSISTENCE
    -- =====================================================
    local SavedWalkSpeed = 16
    local SavedJumpPower = 50

    local function applyStats()
        local char = LP.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = SavedWalkSpeed
                hum.UseJumpPower = true
                hum.JumpPower = SavedJumpPower
            end
        end
    end

    applyStats()
    LP.CharacterAdded:Connect(function()
        task.wait(0.5)
        applyStats()
    end)

    -- =====================================================
    -- MAIN TAB
    -- =====================================================
    local PlayerGroup = MainTab:AddLeftGroupbox({ Name = "Player Mods", Icon = "user" })

    PlayerGroup:CreateSlider({
        Name = "Walk Speed",
        Range = { 16, 250 },
        Increment = 1,
        CurrentValue = 16,
        Flag = "WalkSpeed",
        Callback = function(v)
            SavedWalkSpeed = v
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
            SavedJumpPower = v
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

    -- =====================================================
    -- ADMIN TAB
    -- =====================================================
    local AdminMoveGroup = AdminTab:AddLeftGroupbox({ Name = "Movement / Utility", Icon = "move" })

    -- FLY
    local flyOn = false
    local flySpeed = 50
    local flyBV, flyBG, flyConn

    local function stopFly()
        if flyBV then flyBV:Destroy() flyBV = nil end
        if flyBG then flyBG:Destroy() flyBG = nil end
        if flyConn then flyConn:Disconnect() flyConn = nil end
    end

    local function startFly()
        stopFly()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = hrp

        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBG.P = 1e4
        flyBG.CFrame = hrp.CFrame
        flyBG.Parent = hrp

        flyConn = RunService.RenderStepped:Connect(function()
            local c = LP.Character
            local root = c and c:FindFirstChild("HumanoidRootPart")
            local cam = workspace.CurrentCamera
            if not root or not cam then return end

            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0, 1, 0) end

            flyBV.Velocity = (move.Magnitude > 0) and (move.Unit * flySpeed) or Vector3.zero
            flyBG.CFrame = cam.CFrame
        end)
    end

    LP.CharacterAdded:Connect(function()
        if flyOn then
            task.wait(0.5)
            startFly()
        end
    end)

    AdminMoveGroup:CreateSlider({
        Name = "Fly Speed",
        Range = { 20, 200 },
        Increment = 5,
        CurrentValue = 50,
        Flag = "FlySpeed",
        Callback = function(v) flySpeed = v end,
    })

    AdminMoveGroup:CreateToggle({
        Name = "Fly (WASD + Space/Shift)",
        CurrentValue = false,
        Flag = "Fly",
        Callback = function(on)
            flyOn = on
            if on then
                startFly()
            else
                stopFly()
            end
        end,
    })

    AdminMoveGroup:CreateButton({
        Name = "Teleport to Mouse",
        Callback = function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local cam = workspace.CurrentCamera
            if not hrp or not cam then return end

            local mouse = UserInputService:GetMouseLocation()
            local ray = cam:ViewportPointToRay(mouse.X, mouse.Y)
            local result = workspace:Raycast(ray.Origin, ray.Direction * 1000)
            if result then
                hrp.CFrame = CFrame.new(result.Position + Vector3.new(0, 3, 0))
            end
        end,
    })

    AdminMoveGroup:CreateButton({
        Name = "Server Hop",
        Callback = function()
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
            local ok, res = pcall(function()
                return HttpService:JSONDecode(game:HttpGet(url))
            end)
            if ok and res and res.data then
                for _, srv in ipairs(res.data) do
                    if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP)
                        return
                    end
                end
            end
            Library:Notify({ Title = "Server Hop", Content = "No servers found.", Type = "Error", Duration = 3 })
        end,
    })

    AdminMoveGroup:CreateButton({
        Name = "Rejoin Server",
        Callback = function()
            TeleportService:Teleport(game.PlaceId, LP)
        end,
    })

    -- Player actions
    local PlayerActionGroup = AdminTab:AddRightGroupbox({ Name = "Player Actions", Icon = "users" })
    local selectedPlayer = nil

    local function buildPlayerOptions()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then table.insert(list, p.Name) end
        end
        return #list > 0 and list or { "None" }
    end

    PlayerActionGroup:CreateDropdown({
        Name = "Select Player",
        Options = buildPlayerOptions(),
        CurrentOption = "None",
        AllowNone = true,
        Flag = "TargetPlayer",
        Callback = function(option)
            selectedPlayer = tostring(option)
        end,
    })

    PlayerActionGroup:CreateButton({
        Name = "Teleport to Player",
        Callback = function()
            if not selectedPlayer or selectedPlayer == "None" then return end
            local target = Players:FindFirstChild(selectedPlayer)
            local tHRP = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if tHRP and myHRP then
                myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3)
            end
        end,
    })

    PlayerActionGroup:CreateButton({
        Name = "Kill All (Client)",
        Callback = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local hum = p.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum.Health = 0 end
                end
            end
        end,
    })

    PlayerActionGroup:CreateButton({
        Name = "Fling All (Client)",
        Callback = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local bv = Instance.new("BodyVelocity")
                        bv.Velocity = Vector3.new(math.random(-500,500), 5000, math.random(-500,500))
                        bv.MaxForce = Vector3.new(1e5,1e5,1e5)
                        bv.Parent = hrp
                        task.delay(0.5, function() bv:Destroy() end)
                    end
                end
            end
        end,
    })

    -- Anti-AFK
    local antiAfk = false
    task.spawn(function()
        while true do
            task.wait(50)
            if antiAfk then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0, 0))
                end)
            end
        end
    end)

    PlayerActionGroup:CreateToggle({
        Name = "Anti-AFK",
        CurrentValue = false,
        Flag = "AntiAFK",
        Callback = function(on)
            antiAfk = on
        end,
    })

    -- =====================================================
    -- VISUALS TAB
    -- =====================================================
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
            Lighting.FogEnd = on and 100000 or 1000
        end,
    })

    -- Highlight ESP
    local EspGroup = VisualsTab:AddRightGroupbox({ Name = "ESP Settings", Icon = "radar" })
    local espOn = false
    local espColor = Color3.fromRGB(255, 100, 150)
    local espThread

    local function refreshESP()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hl = p.Character:FindFirstChild("PolyESP")
                if espOn then
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name = "PolyESP"
                        hl.FillTransparency = 0.5
                        hl.OutlineTransparency = 0
                        hl.Adornee = p.Character
                        hl.Parent = p.Character
                    end
                    hl.FillColor = espColor
                    hl.OutlineColor = espColor
                elseif hl then
                    hl:Destroy()
                end
            end
        end
    end

    local function startESP()
        if espThread then return end
        espThread = task.spawn(function()
            while espOn do
                refreshESP()
                task.wait(0.2)
            end
            espThread = nil
        end)
    end

    EspGroup:CreateToggle({
        Name = "Player ESP (Highlight)",
        CurrentValue = false,
        Flag = "PlayerESP",
        Callback = function(on)
            espOn = on
            if on then
                refreshESP()
                startESP()
            else
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Character and p.Character:FindFirstChild("PolyESP") then
                        p.Character.PolyESP:Destroy()
                    end
                end
            end
        end,
    })

    EspGroup:CreateColorPicker({
        Name = "ESP Color",
        Color = Color3.fromRGB(255, 100, 150),
        Flag = "ESPColor",
        Callback = function(color)
            espColor = color
            if espOn then refreshESP() end
        end,
    })

    -- =====================================================
    -- SCRIPTS TAB
    -- =====================================================
    local GameGroup = ScriptsTab:AddLeftGroupbox({ Name = "Supported Games", Icon = "gamepad-2" })

    GameGroup:CreateButton({
        Name = "Load Blox Fruits",
        Callback = function()
            Library:Notify({ Title = "PolyScript", Content = "Blox Fruits loader triggered.", Type = "Info", Duration = 3 })
            -- loadstring(game:HttpGet("YOUR_BLOX_FRUITS_URL"))()
        end,
    })

    GameGroup:CreateButton({
        Name = "Load Arsenal",
        Callback = function()
            Library:Notify({ Title = "PolyScript", Content = "Arsenal loader triggered.", Type = "Info", Duration = 3 })
            -- loadstring(game:HttpGet("YOUR_ARSENAL_URL"))()
        end,
    })

    GameGroup:CreateButton({
        Name = "Load Universal Admin",
        Callback = function()
            Library:Notify({ Title = "PolyScript", Content = "Universal Admin loader triggered.", Type = "Info", Duration = 3 })
            -- loadstring(game:HttpGet("YOUR_ADMIN_URL"))()
        end,
    })

    -- =====================================================
    -- SETTINGS TAB
    -- =====================================================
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
        Name = "Clear Saved Key",
        Icon = "trash",
        Callback = function()
            clearSavedKey()
            Library:Notify({
                Title = "PolyScript",
                Content = "Saved key cleared. Rejoin or re-execute to enter a new key.",
                Type = "Info",
                Duration = 4,
            })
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

-- =========================================================
-- 3. AUTO LOGIN WITH SAVED KEY
-- =========================================================
local hadSavedKey = false
local savedKey = loadSavedKey()

if savedKey then
    hadSavedKey = true
    print("[PolyScript] Found saved key, auto-verifying...")

    local ok, result = pcall(function()
        return Junkie.check_key(savedKey)
    end)

    if ok and type(result) == "table" and result.valid == true then
        getgenv().SCRIPT_KEY = (result.message == "KEYLESS") and "KEYLESS" or savedKey
        print("[PolyScript] Saved key is valid. Loading hub...")

        LoadMainHub()

        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "PolyScript",
                Text = "Auto-logged in with saved key!",
                Duration = 4,
            })
        end)
        return
    else
        print("[PolyScript] Saved key invalid/expired. Clearing and asking for new key.")
        clearSavedKey()
    end
end

-- =========================================================
-- 4. INFINITY UI (KEY GATE) — only if no valid saved key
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

if hadSavedKey then
    task.delay(0.5, function()
        pcall(function()
            InfinityUI:Notify({
                Title = "Key Expired",
                Content = "Your saved key is no longer valid. Please enter a new key.",
                Type = "Warning",
            })
        end)
    end)
end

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

            -- save key for future runs
            saveKey(CurrentKey)
            print("[PolyScript] Key verified and saved.")

            InfinityUI:Notify({ Title = "Success", Content = "Key verified & saved! Loading hub...", Type = "Success" })
            task.wait(0.8)

            pcall(function() AuthWindow:Destroy() end)
            LoadMainHub()
        else
            InfinityUI:Notify({ Title = "Invalid Key", Content = getErrorMessage(result), Type = "Error" })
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
