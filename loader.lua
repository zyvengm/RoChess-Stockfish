-- RoChess Stockfish: post-game PGN analysis overlay
-- Set BACKEND_URL to your deployed HTTPS backend URL before hosting this file.
local BACKEND_URL = "https://YOUR-BACKEND.onrender.com"
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local function getRequest()
    if typeof(request) == "function" then return request end
    if typeof(http_request) == "function" then return http_request end
    if syn and typeof(syn.request) == "function" then return syn.request end
    return nil
end
local httpRequest = getRequest()
if not httpRequest then
    warn("RoChess: executor HTTP request API tidak tersedia.")
    return
end
if BACKEND_URL:find("YOUR%-BACKEND") then
    warn("RoChess: atur BACKEND_URL di loader.lua terlebih dahulu.")
    return
end
BACKEND_URL = BACKEND_URL:gsub("/$", "")

local function post(path, body)
    local response = httpRequest({
        Url = BACKEND_URL .. path,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode(body),
    })
    if not response or (response.StatusCode and response.StatusCode >= 400) then
        error("Backend HTTP error: " .. tostring(response and response.StatusCode))
    end
    local decoded = HttpService:JSONDecode(response.Body or "{}")
    if decoded.error then error(decoded.error) end
    return decoded
end

local parent
if typeof(gethui) == "function" then
    parent = gethui()
else
    parent = CoreGui
end
local old = parent:FindFirstChild("RoChessStockfish")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RoChessStockfish"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local function make(class, props, parentObj)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parentObj
    return obj
end
local blue = Color3.fromRGB(42, 112, 255)
local panel = make("Frame", {Size=UDim2.fromOffset(350, 480), Position=UDim2.new(0.5,-175,0.5,-240), BackgroundColor3=Color3.fromRGB(12,12,14), BorderSizePixel=0}, gui)
make("UICorner", {CornerRadius=UDim.new(0,10)}, panel)
make("UIStroke", {Color=blue, Thickness=1.5}, panel)
local title = make("TextLabel", {Size=UDim2.new(1,-70,0,38), Position=UDim2.fromOffset(12,0), BackgroundTransparency=1, Text="RoChess!  Stockfish", TextColor3=Color3.new(1,1,1), Font=Enum.Font.Code, TextSize=16, TextXAlignment=Enum.TextXAlignment.Left}, panel)
local close = make("TextButton", {Size=UDim2.fromOffset(32,30), Position=UDim2.new(1,-40,0,4), BackgroundTransparency=1, Text="×", TextColor3=Color3.fromRGB(180,180,180), Font=Enum.Font.Code, TextSize=22}, panel)
local tabs = make("Frame", {Size=UDim2.new(1,-20,0,34), Position=UDim2.fromOffset(10,42), BackgroundTransparency=1}, panel)
local tabLabel = make("TextLabel", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="POST-GAME  |  RECORDER  |  SETTINGS", TextColor3=blue, Font=Enum.Font.Code, TextSize=12}, tabs)
local status = make("TextLabel", {Size=UDim2.new(1,-24,0,34), Position=UDim2.fromOffset(12,82), BackgroundColor3=Color3.fromRGB(20,20,23), Text="Status: waiting for completed-game PGN", TextColor3=Color3.fromRGB(190,190,190), Font=Enum.Font.Code, TextSize=12, TextWrapped=true}, panel)
local pgnBox = make("TextBox", {Size=UDim2.new(1,-24,0,150), Position=UDim2.fromOffset(12,126), BackgroundColor3=Color3.fromRGB(22,22,25), TextColor3=Color3.fromRGB(235,235,235), PlaceholderColor3=Color3.fromRGB(120,120,120), PlaceholderText="Paste PGN here AFTER the public match ends...", Text="", ClearTextOnFocus=false, MultiLine=true, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, Font=Enum.Font.Code, TextSize=12}, panel)
make("UICorner", {CornerRadius=UDim.new(0,5)}, pgnBox)
local depthLabel = make("TextLabel", {Size=UDim2.fromOffset(100,28), Position=UDim2.fromOffset(12,286), BackgroundTransparency=1, Text="Depth: 12", TextColor3=Color3.fromRGB(190,190,190), Font=Enum.Font.Code, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, panel)
local depth = 12
local depthBtn = make("TextButton", {Size=UDim2.fromOffset(90,28), Position=UDim2.fromOffset(112,286), BackgroundColor3=Color3.fromRGB(28,28,32), Text="Change", TextColor3=Color3.new(1,1,1), Font=Enum.Font.Code, TextSize=12}, panel)
local analyze = make("TextButton", {Size=UDim2.new(1,-24,0,36), Position=UDim2.fromOffset(12,322), BackgroundColor3=blue, Text="Analyze completed game", TextColor3=Color3.new(1,1,1), Font=Enum.Font.Code, TextSize=14}, panel)
local results = make("ScrollingFrame", {Size=UDim2.new(1,-24,1,-372), Position=UDim2.fromOffset(12,366), BackgroundColor3=Color3.fromRGB(18,18,20), BorderSizePixel=0, CanvasSize=UDim2.new(), ScrollBarThickness=5}, panel)
local layout = make("UIListLayout", {Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder}, results)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() results.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8) end)

-- Drag panel by its title bar.
local dragging, dragStart, startPos = false, nil, nil
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = panel.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
title.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
close.MouseButton1Click:Connect(function() gui:Destroy() end)
depthBtn.MouseButton1Click:Connect(function()
    depth = depth == 12 and 16 or (depth == 16 and 20 or 12)
    depthLabel.Text = "Depth: " .. depth
end)

local busy = false
analyze.MouseButton1Click:Connect(function()
    if busy then return end
    local pgn = pgnBox.Text
    if #pgn < 8 then status.Text = "Status: paste a completed-game PGN first"; return end
    busy = true; analyze.Text = "Analyzing after game..."; status.Text = "Status: importing PGN"
    for _, child in ipairs(results:GetChildren()) do if child:IsA("TextLabel") then child:Destroy() end end
    task.spawn(function()
        local ok, err = pcall(function()
            local parsed = post("/api/pgn", {pgn=pgn})
            local fens = parsed.fens or {}
            if #fens < 2 then error("PGN has no moves to analyze") end
            for idx = 1, #fens - 1 do
                status.Text = string.format("Status: post-game analysis %d / %d", idx, #fens - 1)
                local data = post("/api/analisis", {fen=fens[idx], depth=depth, lines=1})
                local line = data.lines and data.lines[1]
                if line then
                    local score = line.mate ~= nil and ("mate " .. tostring(line.mate)) or (tostring(line.cp or 0) .. " cp")
                    local label = make("TextLabel", {Size=UDim2.new(1,-10,0,48), BackgroundColor3=Color3.fromRGB(27,27,31), TextColor3=Color3.fromRGB(225,225,225), TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Center, TextWrapped=true, Font=Enum.Font.Code, TextSize=11, Text=string.format("Ply %d  |  %s  |  %s  |  depth %s\n%s", idx, tostring(line.best), score, tostring(line.depth), tostring(line.pv))}, results)
                end
                task.wait(0.15)
            end
            status.Text = "Status: completed. Review this analysis after the match."
        end)
        if not ok then status.Text = "Status: " .. tostring(err) end
        busy = false; analyze.Text = "Analyze completed game"
    end)
end)
print("RoChess Stockfish loaded. Post-game analysis only.")
