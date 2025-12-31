-- ESP ITEMS (NAME + VALUE + FILTER + COLOR)
local ESPItemsEnabled = false
local ItemESP = {}

local function getItemValue(item)
    for _, v in pairs(item:GetDescendants()) do
        if (v:IsA("IntValue") or v:IsA("NumberValue")) and
           (v.Name:lower():find("value") or v.Name:lower():find("price")) then
            return v.Value
        end
    end
    return tonumber(item:GetAttribute("Value") or item:GetAttribute("Price")) or 0
end

local function createItemESP(item)
    if ItemESP[item] then return end
    local part = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart")
    if not part then return end
    if not item:FindFirstChildWhichIsA("ProximityPrompt", true) then return end

    local value = getItemValue(item)
    if value < MIN_ITEM_VALUE then return end -- 🔥 FILTRO

    local gui = Instance.new("BillboardGui", part)
    gui.Adornee = part
    gui.Size = UDim2.new(0, 150, 0, 36)
    gui.StudsOffset = Vector3.new(0, 2.5, 0)
    gui.AlwaysOnTop = true

    local txt = Instance.new("TextLabel", gui)
    txt.Size = UDim2.new(1,0,1,0)
    txt.BackgroundTransparency = 1
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 12
    txt.TextStrokeTransparency = 0.3
    txt.TextWrapped = true
    txt.TextColor3 = colorByValue(value)
    txt.Text = item.Name .. "\n$" .. value

    ItemESP[item] = gui
end

local function toggleESPItems()
    ESPItemsEnabled = not ESPItemsEnabled
    if ESPItemsEnabled then
        for _, o in pairs(workspace:GetDescendants()) do
            if o:IsA("Model") or o:IsA("Folder") then
                createItemESP(o)
            end
        end
        workspace.DescendantAdded:Connect(function(o)
            if ESPItemsEnabled then createItemESP(o) end
        end)
    else
        for _, g in pairs(ItemESP) do g:Destroy() end
        ItemESP = {}
    end
end
