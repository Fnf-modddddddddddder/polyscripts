-- =========================================================
-- POLYSCRIPT: INFINITY UI KEY GATE + OUROBOROS MAIN HUB
-- (Jnkie SDK Verification)
-- =========================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local _0x5D64 = game:GetService("Players")
local _0x6844 = game:GetService("UserInputService")
local _0x3E0A = game:GetService("RunService")
local _0x4B16 = game:GetService("Lighting")
local _0xFB5B = _0x5D64.LocalPlayer

-- =========================================================
-- CONFIGURATION (MATCHES YOUR JNKIE DASHBOARD)
-- =========================================================
local _0x5C96 = {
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
local _0x32A5 = {
    KEY_INVALID       = "The key is invalid.",
    KEY_EXPIRED       = "This key has expired.",
    HWID_BANNED       = "This device is banned.",
    SERVICE_NOT_FOUND = "Service not found. Check provider/service/identifier.",
    SERVICE_MISMATCH  = "This key belongs to a different service.",
    PREMIUM_REQUIRED  = "A premium key is required.",
    RATE_LIMITED      = "Too many requests. Wait a few minutes.",
}

local function _0x9AFE(_0xF1B6)
    if type(_0xF1B6) ~= "table" then
        return tostring(_0xF1B6 or "Unknown error")
    end
    local _0x0C49 = _0xF1B6.error or _0xF1B6.message or "UNKNOWN"
    return _0x32A5[_0x0C49] or tostring(_0x0C49)
end

-- =========================================================
-- 1. LOAD JNKIE SDK
-- =========================================================
local function _0x0AAF()
    local _0xD3E0, _0x7509 = pcall(function()
        return game:HttpGet(_0x5C96.SDK_URL, true)
    end)
    if _0xD3E0 and type(_0x7509) == "string" and #_0x7509 > 100 then
        return _0x7509
    end

    local _0xBE98 = request or http_request or (syn and syn.request) or (http and http.request)
    if _0xBE98 then
        local _0xCE80, _0xE233 = pcall(function()
            return _0xBE98({
                Url = _0x5C96.SDK_URL,
                Method = "GET",
                Headers = { ["User-Agent"] = "Roblox/WinInet" }
            })
        end)
        if _0xCE80 and _0xE233 and _0xE233.Body and #_0xE233.Body > 100 then
            return _0xE233.Body
        end
    end
    return nil
end

local _0x674E = _0x0AAF()
if not _0x674E then
    warn("[PolyScript] Failed to fetch Jnkie SDK from " .. _0x5C96.SDK_URL)
    return
end

local _0xD832, _0xB9C4 = loadstring(_0x674E)
if not _0xD832 then
    warn("[PolyScript] SDK compile error:", _0xB9C4)
    return
end

local _0x0482, _0x4A34 = pcall(_0xD832)
if not _0x0482 or type(_0x4A34) ~= "table" then
    warn("[PolyScript] SDK load error:", _0x4A34)
    return
end

_0x4A34.provider   = _0x5C96.JNKIE_PROVIDER
_0x4A34.service    = _0x5C96.JNKIE_SERVICE
_0x4A34.identifier = _0x5C96.JNKIE_IDENTIFIER

-- =========================================================
-- FORWARD DECLARE HUB LOADER
-- =========================================================
local _0x10BE

-- =========================================================
-- 2. INFINITY UI (KEY SYSTEM)
-- =========================================================
getgenv().LiquidGlassSkipIntro = true
local _0x61AF = loadstring(game:HttpGet("https://raw.githubusercontent.com/WithKevinDev/InfinityUI/main/dist/LiquidGlass.lua"))()

_0x61AF:SetConfigFolder("PolyScript")

local _0x1B71 = _0x61AF:CreateWindow({
    Title = "PolyScript",
    Subtitle = "Authentication",
    Icon = "lock",
    Accent = "#5E5CE6",
})

local _0x0934 = _0x1B71:AddTab({ Title = "Login", Icon = "key" })
local _0x8185 = _0x0934:AddSection("Key System")

local _0x3A31 = ""

_0x8185:AddInput({
    Title = "Enter Key",
    Placeholder = "Poly-XXXX-XXXX-XXXX",
    Callback = function(Value)
        _0x3A31 = Value
    end
})

_0x8185:AddButton({
    Title = "Verify Key",
    Icon = "check-circle",
    Callback = function()
        if _0x3A31 == "" or _0x3A31 == nil then
            _0x61AF:Notify({ Title = "Error", Content = "Please enter a key!", Type = "Error" })
            return
        end

        _0x61AF:Notify({ Title = "Checking", Content = "Verifying with Jnkie...", Type = "Info" })

        local _0xD3E0, _0xF1B6 = pcall(function()
            return _0x4A34.check_key(_0x3A31)
        end)

        print("[PolyScript] check_key ok:", _0xD3E0)
        print("[PolyScript] result:", _0xF1B6)

        if _0xD3E0 and type(_0xF1B6) == "table" and _0xF1B6.valid == true then
            getgenv().SCRIPT_KEY = (_0xF1B6.message == "KEYLESS") and "KEYLESS" or _0x3A31

            _0x61AF:Notify({ Title = "Success", Content = "Key verified! Loading hub...", Type = "Success" })
            task.wait(0.8)

            pcall(function() _0x1B71:Destroy() end)
            _0x10BE()
        else
            local _0xDF6D = _0x9AFE(_0xF1B6)
            _0x61AF:Notify({ Title = "Invalid Key", Content = _0xDF6D, Type = "Error" })
        end
    end
})

_0x8185:AddButton({
    Title = "Get Key (Discord)",
    Icon = "external-link",
    Callback = function()
        setclipboard(_0x5C96.DISCORD_INVITE)
        _0x61AF:Notify({ Title = "Copied", Content = "Discord invite copied!", Type = "Success" })
    end
})

-- =========================================================
-- 3. OUROBOROS UI (MAIN HUB)
-- =========================================================
local function _0xF4DE()
    local _0xD3E0, _0xF1B6 = pcall(function()
        local _0x5CD8, _0xA662 = loadstring(game:HttpGet(_0x5C96.OUROBOROS_URL))
        if type(_0x5CD8) ~= "function" then error("compile: " .. tostring(_0xA662), 0) end
        local _0xAA22 = _0x5CD8()
        if type(_0xAA22) ~= "table" then error("not a table", 0) end
        return _0xAA22
    end)
    if not _0xD3E0 then
        warn("[PolyScript] Ouroboros failed:", _0xF1B6)
        return nil
    end
    return _0xF1B6
end

_0x10BE = function()
    local _0xF715 = _0xF4DE()
    if not _0xF715 then return end

    _0xF715:SetDefaultTheme("Rose")

    local _0x584F = "PolyScript"
    local _0xFF5F = "v1.0"

    local _0xF95D = _0xF715:CreateWindow({
        Name = _0x584F,
        LoadingSubtitle = _0xFF5F,
        ToggleUIKeybind = "RightControl",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "PolyScript",
            FileName = "default",
        },
        ToggleButton = { Platform = "Mobile" },
        Home = {
            Title = "Welcome to " .. _0x584F .. "!",
            Tier = _0xFF5F,
            Discord = _0x5C96.DISCORD_INVITE,
            Website = "https://jnkie.com",
            Stats = { "Players", "Session", "FPS", "Ping" },
        },
    })

    local _0x5672 = _0xF95D:CreateTab({ Name = "Main", Icon = "house" })
    local _0xD5E5 = _0xF95D:CreateTab({ Name = "Visuals", Icon = "eye" })
    local _0x9E42 = _0xF95D:CreateTab({ Name = "Scripts", Icon = "code" })
    local _0xFAA9 = _0xF95D:CreateTab({ Name = "Settings", Icon = "settings" })

    -- MAIN
    local _0x9F18 = _0x5672:AddLeftGroupbox({ Name = "Player Mods", Icon = "user" })

    _0x9F18:CreateSlider({
        Name = "Walk Speed",
        Range = { 16, 250 },
        Increment = 1,
        CurrentValue = 16,
        Flag = "WalkSpeed",
        Callback = function(v)
            local _0xD407 = _0xFB5B.Character
            if _0xD407 and _0xD407:FindFirstChildOfClass("Humanoid") then
                _0xD407:FindFirstChildOfClass("Humanoid").WalkSpeed = v
            end
        end,
    })

    _0x9F18:CreateSlider({
        Name = "Jump Power",
        Range = { 50, 250 },
        Increment = 1,
        CurrentValue = 50,
        Flag = "JumpPower",
        Callback = function(v)
            local _0xD407 = _0xFB5B.Character
            if _0xD407 and _0xD407:FindFirstChildOfClass("Humanoid") then
                _0xD407:FindFirstChildOfClass("Humanoid").UseJumpPower = true
                _0xD407:FindFirstChildOfClass("Humanoid").JumpPower = v
            end
        end,
    })

    _0x9F18:CreateToggle({
        Name = "Infinite Jump",
        CurrentValue = false,
        Flag = "InfJump",
        Callback = function(on)
            if on then
                getgenv().PolyJumpConn = _0x6844.JumpRequest:Connect(function()
                    local _0xF11B = _0xFB5B.Character and _0xFB5B.Character:FindFirstChildOfClass("Humanoid")
                    if _0xF11B then _0xF11B:ChangeState(Enum.HumanoidStateType.Jumping) end
                end)
            else
                if getgenv().PolyJumpConn then
                    getgenv().PolyJumpConn:Disconnect()
                    getgenv().PolyJumpConn = nil
                end
            end
        end,
    })

    local _0xD438 = _0x5672:AddRightGroupbox({ Name = "Movement", Icon = "move" })

    _0xD438:CreateToggle({
        Name = "Noclip",
        CurrentValue = false,
        Flag = "Noclip",
        Callback = function(on)
            if on then
                getgenv().PolyNoclipConn = _0x3E0A.Stepped:Connect(function()
                    local _0xD407 = _0xFB5B.Character
                    if _0xD407 then
                        for _, p in ipairs(_0xD407:GetDescendants()) do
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

    _0xD438:CreateButton({
        Name = "Reset Character",
        Callback = function()
            local _0xD407 = _0xFB5B.Character
            if _0xD407 and _0xD407:FindFirstChildOfClass("Humanoid") then
                _0xD407:FindFirstChildOfClass("Humanoid").Health = 0
            end
        end,
    })

    -- VISUALS
    local _0x5278 = _0xD5E5:AddLeftGroupbox({ Name = "Environment", Icon = "sun" })

    _0x5278:CreateToggle({
        Name = "Fullbright",
        CurrentValue = false,
        Flag = "Fullbright",
        Callback = function(on)
            if on then
                _0x4B16.Ambient = Color3.fromRGB(178, 178, 178)
                _0x4B16.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
                _0x4B16.Brightness = 2
            else
                _0x4B16.Ambient = Color3.fromRGB(70, 70, 70)
                _0x4B16.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
                _0x4B16.Brightness = 1
            end
        end,
    })

    _0x5278:CreateToggle({
        Name = "Remove Fog",
        CurrentValue = false,
        Flag = "NoFog",
        Callback = function(on)
            if on then
                _0x4B16.FogEnd = 100000
            else
                _0x4B16.FogEnd = 1000
            end
        end,
    })

    local _0x135B = _0xD5E5:AddRightGroupbox({ Name = "ESP Settings", Icon = "radar" })

    _0x135B:CreateToggle({
        Name = "Player ESP",
        CurrentValue = false,
        Flag = "PlayerESP",
        Callback = function(v)
            print("[PolyScript] ESP:", v)
        end,
    })

    _0x135B:CreateDropdown({
        Name = "ESP Style",
        Options = { "Normal Box", "Corner Box", "Filled Box" },
        CurrentOption = "Normal Box",
        AllowNone = false,
        Flag = "ESPBoxStyle",
        Callback = function(option) end,
    })

    -- SCRIPTS
    local _0x77CF = _0x9E42:AddLeftGroupbox({ Name = "Supported Games", Icon = "gamepad-2" })

    _0x77CF:CreateButton({
        Name = "Load Blox Fruits",
        Callback = function()
            _0xF715:Notify({ Title = "PolyScript", Content = "Loading Blox Fruits...", Type = "Info", Duration = 3 })
        end,
    })

    _0x77CF:CreateButton({
        Name = "Load Arsenal",
        Callback = function()
            _0xF715:Notify({ Title = "PolyScript", Content = "Loading Arsenal...", Type = "Info", Duration = 3 })
        end,
    })

    _0x77CF:CreateButton({
        Name = "Load Universal Admin",
        Callback = function()
            _0xF715:Notify({ Title = "PolyScript", Content = "Loading Admin...", Type = "Info", Duration = 3 })
        end,
    })

    -- SETTINGS
    local _0x80F7 = _0xFAA9:AddLeftGroupbox({ Name = "Menu", Icon = "monitor" })

    _0x80F7:CreateKeybind({
        Name = "Toggle UI",
        CurrentKeybind = "RightControl",
        Flag = "ToggleUIKey",
        Callback = function() end,
        OnChanged = function(key)
            _0xF95D:SetKeybind(key)
        end,
    })

    _0x80F7:CreateButton({
        Name = "Unload UI",
        Icon = "power",
        Callback = function()
            _0xF715:Confirm({
                Title = "Unload PolyScript?",
                ConfirmText = "Unload",
                Callback = function()
                    _0xF95D:Destroy()
                end,
            })
        end,
    })

    _0xFAA9:CreateConfigManager({ Name = "Configs", Side = "Left" })
    _0xFAA9:CreateThemeManager({ Name = "Themes", Side = "Right" })

    _0xF95D:LoadAutoload()

    _0xF715:Notify({
        Title = _0x584F,
        Content = "Loaded successfully! Press RightControl to toggle.",
        Type = "Success",
        Duration = 5,
    })
end