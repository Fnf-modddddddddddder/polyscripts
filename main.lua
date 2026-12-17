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

    -- ============ FLING HELPERS ============
    local function applyFling(char)
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        pcall(function()
            -- Launch with BodyVelocity
            local bv = Instance.new("BodyVelocity")
            bv.Name = "PolyFling"
            bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bv.Velocity = Vector3.new(math.random(-5000, 5000), 5000, math.random(-5000, 5000))
            bv.Parent = hrp

            -- Spin for ragdoll effect
            local bav = Instance.new("BodyAngularVelocity")
            bav.Name = "PolyFling"
            bav.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
            bav.AngularVelocity = Vector3.new(math.random(-80, 80), math.random(-80, 80), math.random(-80, 80))
            bav.Parent = hrp

            task.delay(1.5, function()
                pcall(function() bv:Destroy() end)
                pcall(function() bav:Destroy() end)
            end)
        end)
    end

    local function applyVoid(char)
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        pcall(function()
            hrp.CFrame = CFrame.new(0, -1000, 0)
        end)
    end

    PlayerActionGroup:CreateButton({
        Name = "Fling Selected Player",
        Callback = function()
            if not selectedPlayer or selectedPlayer == "None" then return end
            local p = Players:FindFirstChild(selectedPlayer)
            if p and p.Character then applyFling(p.Character) end
        end,
    })

    PlayerActionGroup:CreateButton({
        Name = "Send Selected to Void",
        Callback = function()
            if not selectedPlayer or selectedPlayer == "None" then return end
            local p = Players:FindFirstChild(selectedPlayer)
            if p and p.Character then applyVoid(p.Character) end
        end,
    })

    PlayerActionGroup:CreateButton({
        Name = "Fling All Players",
        Callback = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    applyFling(p.Character)
                end
            end
        end,
    })

    PlayerActionGroup:CreateButton({
        Name = "Send All to Void",
        Callback = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    applyVoid(p.Character)
                end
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
