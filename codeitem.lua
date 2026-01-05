-- ============================================
-- 🔥 ITEM/TOOL CODE FORCE EXTRACTOR - يجيب كل أكواد Lua من كل Items و Tools
-- للهاتف: loadstring(game:HttpGet(""))()
-- ============================================

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local HttpService = game:GetService("HttpService")

print("🔥 ITEM/TOOL CODE EXTRACTOR LOADING...")

-- قاعدة بيانات كاملة لكل الأكواد
local ITEM_CODE_DATABASE = {
    TOOLS = {},           -- كل الأدوات مع أكوادها
    ITEMS = {},           -- كل العناصر مع أكوادها
    INVENTORY = {},       -- كل الأشياء في Inventory
    BACKPACK = {},        -- كل الأشياء في Backpack
    ALL_CODES = {},       -- كل الأكواد مجتمعة
    TOTAL_EXTRACTED = 0   -- إجمالي الأكواد المستخرجة
}

-- 🔥 بحث قسري لكل الأكواد من Items و Tools
function FORCE_EXTRACT_ALL_CODES()
    print("🔥 FORCE EXTRACTING ALL CODES FROM ALL ITEMS AND TOOLS...")
    
    -- إعادة تهيئة
    ITEM_CODE_DATABASE = {
        TOOLS = {},
        ITEMS = {},
        INVENTORY = {},
        BACKPACK = {},
        ALL_CODES = {},
        TOTAL_EXTRACTED = 0
    }
    
    local extractStart = tick()
    local totalItemsFound = 0
    
    -- 1. 🔥 مسح Backpack كامل (كل الأدوات)
    print("🔥 Scanning Backpack...")
    if localPlayer:FindFirstChild("Backpack") then
        for _, obj in pairs(localPlayer.Backpack:GetChildren()) do
            if obj:IsA("Tool") then
                local extracted = EXTRACT_CODES_FROM_TOOL(obj)
                if extracted then
                    totalItemsFound = totalItemsFound + 1
                end
            elseif obj:IsA("HopperBin") then
                local extracted = EXTRACT_CODES_FROM_ITEM(obj, "HopperBin")
                if extracted then
                    totalItemsFound = totalItemsFound + 1
                end
            else
                -- أي عنصر آخر في Backpack
                local extracted = EXTRACT_CODES_FROM_ITEM(obj, "Item")
                if extracted then
                    totalItemsFound = totalItemsFound + 1
                end
            end
        end
    end
    
    -- 2. 🔥 مسح Character Inventory
    print("🔥 Scanning Character...")
    if localPlayer.Character then
        for _, part in pairs(localPlayer.Character:GetDescendants()) do
            -- الأدوات في اليد
            if part:IsA("Tool") then
                local extracted = EXTRACT_CODES_FROM_TOOL(part)
                if extracted then
                    totalItemsFound = totalItemsFound + 1
                end
            end
            
            -- العناصر على الجسم
            if part:IsA("Accessory") or part:IsA("Hat") then
                local extracted = EXTRACT_CODES_FROM_ITEM(part, "Accessory")
                if extracted then
                    totalItemsFound = totalItemsFound + 1
                end
            end
            
            -- أي Part مع scripts
            if part:IsA("Part") or part:IsA("MeshPart") then
                if hasScripts(part) then
                    local extracted = EXTRACT_CODES_FROM_ITEM(part, "Wearable")
                    if extracted then
                        totalItemsFound = totalItemsFound + 1
                    end
                end
            end
        end
    end
    
    -- 3. 🔥 مسح ReplicatedStorage للـ Items
    print("🔥 Scanning ReplicatedStorage for items...")
    if game:FindFirstChild("ReplicatedStorage") then
        -- البحث في مجلدات Items
        local itemFolders = {
            "Items", "Tools", "Weapons", "Gear", 
            "Accessories", "Hats", "Clothing"
        }
        
        for _, folderName in pairs(itemFolders) do
            local folder = game.ReplicatedStorage:FindFirstChild(folderName)
            if folder then
                for _, item in pairs(folder:GetDescendants()) do
                    if item:IsA("Tool") or item:IsA("Model") or 
                       item:IsA("Part") or item:IsA("MeshPart") then
                        
                        if item:IsA("Tool") then
                            EXTRACT_CODES_FROM_TOOL(item)
                        else
                            EXTRACT_CODES_FROM_ITEM(item, folderName)
                        end
                    end
                end
            end
        end
    end
    
    -- 4. 🔥 مسح Workspace للـ Items المنسوخة
    print("🔥 Scanning Workspace for spawned items...")
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") then
            EXTRACT_CODES_FROM_TOOL(obj)
        elseif (obj:IsA("Model") or obj:IsA("Part")) and hasScripts(obj) then
            EXTRACT_CODES_FROM_ITEM(obj, "Workspace")
        end
    end
    
    -- 5. 🔥 مسح مجلدات اللعبة للـ Items
    print("🔥 Scanning game folders...")
    for _, service in pairs({workspace, game:GetService("ReplicatedStorage")}) do
        for _, folder in pairs(service:GetChildren()) do
            if folder.Name:lower():find("item") or 
               folder.Name:lower():find("tool") or 
               folder.Name:lower():find("weapon") then
                
                for _, item in pairs(folder:GetDescendants()) do
                    if item:IsA("Tool") or item:IsA("Model") then
                        if item:IsA("Tool") then
                            EXTRACT_CODES_FROM_TOOL(item)
                        else
                            EXTRACT_CODES_FROM_ITEM(item, folder.Name)
                        end
                    end
                end
            end
        end
    end
    
    local extractTime = tick() - extractStart
    print(string.format("\n🔥 EXTRACTION COMPLETE in %.2f seconds!", extractTime))
    print("🔥 Found: " .. totalItemsFound .. " total items with codes")
    print("🔥 Total codes extracted: " .. ITEM_CODE_DATABASE.TOTAL_EXTRACTED)
    print("📦 Tools: " .. #ITEM_CODE_DATABASE.TOOLS)
    print("📁 Items: " .. #ITEM_CODE_DATABASE.ITEMS)
    
    return ITEM_CODE_DATABASE
end

-- 🔥 التحقق إذا كان فيه scripts
function hasScripts(obj)
    for _, child in pairs(obj:GetDescendants()) do
        if child:IsA("Script") or child:IsA("LocalScript") or 
           child:IsA("ModuleScript") then
            return true
        end
    end
    return false
end

-- 🔥 استخراج الأكواد من Tool
function EXTRACT_CODES_FROM_TOOL(tool)
    local toolData = {
        Name = tool.Name,
        Type = "Tool",
        Location = tool:GetFullName(),
        Scripts = {},
        Modules = {},
        Locals = {},
        Remotes = {},
        AllCodes = "",
        TotalCodes = 0
    }
    
    local codesFound = 0
    
    -- مسح كل Descendants
    for _, child in pairs(tool:GetDescendants()) do
        codesFound = codesFound + EXTRACT_CODE_FROM_CHILD(child, toolData)
    end
    
    -- إذا وجدنا أكواد، نضيفه للقاعدة
    if codesFound > 0 then
        toolData.TotalCodes = codesFound
        
        table.insert(ITEM_CODE_DATABASE.TOOLS, toolData)
        table.insert(ITEM_CODE_DATABASE.ALL_CODES, toolData)
        ITEM_CODE_DATABASE.TOTAL_EXTRACTED = ITEM_CODE_DATABASE.TOTAL_EXTRACTED + codesFound
        
        print("✅ Tool: " .. tool.Name .. " - " .. codesFound .. " codes")
        return true
    end
    
    return false
end

-- 🔥 استخراج الأكواد من Item
function EXTRACT_CODES_FROM_ITEM(item, itemType)
    local itemData = {
        Name = item.Name,
        Type = itemType or "Item",
        Class = item.ClassName,
        Location = item:GetFullName(),
        Scripts = {},
        Modules = {},
        Locals = {},
        Remotes = {},
        AllCodes = "",
        TotalCodes = 0
    }
    
    local codesFound = 0
    
    -- مسح كل Descendants
    for _, child in pairs(item:GetDescendants()) do
        codesFound = codesFound + EXTRACT_CODE_FROM_CHILD(child, itemData)
    end
    
    -- إذا وجدنا أكواد، نضيفه للقاعدة
    if codesFound > 0 then
        itemData.TotalCodes = codesFound
        
        table.insert(ITEM_CODE_DATABASE.ITEMS, itemData)
        table.insert(ITEM_CODE_DATABASE.ALL_CODES, itemData)
        ITEM_CODE_DATABASE.TOTAL_EXTRACTED = ITEM_CODE_DATABASE.TOTAL_EXTRACTED + codesFound
        
        print("✅ Item: " .. item.Name .. " (" .. item.ClassName .. ") - " .. codesFound .. " codes")
        return true
    end
    
    return false
end

-- 🔥 استخراج الكود من child معين
function EXTRACT_CODE_FROM_CHILD(child, parentData)
    local codesFound = 0
    
    -- Script
    if child:IsA("Script") then
        local source = ""
        pcall(function()
            source = child.Source
        end)
        
        if source and source ~= "" then
            local scriptData = {
                Name = child.Name,
                Type = "Script",
                Source = source,
                Path = child:GetFullName()
            }
            
            table.insert(parentData.Scripts, scriptData)
            codesFound = codesFound + 1
            
            parentData.AllCodes = parentData.AllCodes .. 
                "=== SCRIPT: " .. child.Name .. " ===\n" .. 
                source .. "\n\n"
        end
    
    -- LocalScript
    elseif child:IsA("LocalScript") then
        local source = ""
        pcall(function()
            source = child.Source
        end)
        
        if source and source ~= "" then
            local localData = {
                Name = child.Name,
                Type = "LocalScript",
                Source = source,
                Path = child:GetFullName()
            }
            
            table.insert(parentData.Locals, localData)
            codesFound = codesFound + 1
            
            parentData.AllCodes = parentData.AllCodes .. 
                "=== LOCAL SCRIPT: " .. child.Name .. " ===\n" .. 
                source .. "\n\n"
        end
    
    -- ModuleScript
    elseif child:IsA("ModuleScript") then
        local source = ""
        pcall(function()
            local module = require(child)
            if type(module) == "table" then
                source = HttpService:JSONEncode(module)
            else
                source = tostring(module)
            end
        end)
        
        if source and source ~= "" then
            local moduleData = {
                Name = child.Name,
                Type = "ModuleScript",
                Source = source,
                Path = child:GetFullName()
            }
            
            table.insert(parentData.Modules, moduleData)
            codesFound = codesFound + 1
            
            parentData.AllCodes = parentData.AllCodes .. 
                "=== MODULE: " .. child.Name .. " ===\n" .. 
                source .. "\n\n"
        end
    
    -- RemoteEvent/RemoteFunction
    elseif child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
        local remoteData = {
            Name = child.Name,
            Type = child.ClassName,
            Path = child:GetFullName()
        }
        
        table.insert(parentData.Remotes, remoteData)
        codesFound = codesFound + 1
        
        parentData.AllCodes = parentData.AllCodes .. 
            "=== REMOTE: " .. child.Name .. " (" .. child.ClassName .. ") ===\n" ..
            "Path: " .. child:GetFullName() .. "\n\n"
    
    -- StringValue مع أكواد Lua
    elseif child:IsA("StringValue") and child.Name:lower():find("script") then
        local source = child.Value
        if source and source ~= "" and source:find("function") then
            local stringData = {
                Name = child.Name,
                Type = "StringValue Script",
                Source = source,
                Path = child:GetFullName()
            }
            
            table.insert(parentData.Scripts, stringData)
            codesFound = codesFound + 1
            
            parentData.AllCodes = parentData.AllCodes .. 
                "=== STRING SCRIPT: " .. child.Name .. " ===\n" .. 
                source .. "\n\n"
        end
    end
    
    return codesFound
end

-- 🎨 واجهة استخراج الأكواد
function CREATE_ITEM_CODE_EXTRACTOR_UI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ItemCodeExtractorUI"
    gui.ResetOnSpawn = false
    gui.Parent = localPlayer:WaitForChild("PlayerGui")
    
    -- الإطار الرئيسي
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0.95, 0, 0.9, 0)
    mainFrame.Position = UDim2.new(0.025, 0, 0.05, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = gui
    
    -- العنوان
    local title = Instance.new("TextLabel")
    title.Text = "🔥 ITEM/TOOL CODE EXTRACTOR"
    title.Size = UDim2.new(1, 0, 0.07, 0)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 16
    title.TextScaled = true
    title.Parent = mainFrame
    
    -- زر الاستخراج القسري
    local extractBtn = Instance.new("TextButton")
    extractBtn.Name = "ExtractBtn"
    extractBtn.Text = "🔥 EXTRACT ALL ITEM CODES NOW!"
    extractBtn.Size = UDim2.new(0.95, 0, 0.1, 0)
    extractBtn.Position = UDim2.new(0.025, 0, 0.08, 0)
    extractBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    extractBtn.TextColor3 = Color3.new(1, 1, 1)
    extractBtn.Font = Enum.Font.GothamBlack
    extractBtn.TextSize = 18
    extractBtn.TextScaled = true
    extractBtn.Parent = mainFrame
    
    -- التبويبات
    local tabFrame = Instance.new("Frame")
    tabFrame.Size = UDim2.new(0.95, 0, 0.06, 0)
    tabFrame.Position = UDim2.new(0.025, 0, 0.19, 0)
    tabFrame.BackgroundTransparency = 1
    tabFrame.Parent = mainFrame
    
    local toolsTab = Instance.new("TextButton")
    toolsTab.Text = "🛠️ TOOLS"
    toolsTab.Size = UDim2.new(0.23, 0, 1, 0)
    toolsTab.Position = UDim2.new(0, 0, 0, 0)
    toolsTab.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    toolsTab.TextColor3 = Color3.new(1, 1, 1)
    toolsTab.Font = Enum.Font.GothamBold
    toolsTab.TextSize = 12
    toolsTab.TextScaled = true
    toolsTab.Parent = tabFrame
    
    local itemsTab = Instance.new("TextButton")
    itemsTab.Text = "📦 ITEMS"
    itemsTab.Size = UDim2.new(0.23, 0, 1, 0)
    itemsTab.Position = UDim2.new(0.25, 0, 0, 0)
    itemsTab.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
    itemsTab.TextColor3 = Color3.new(1, 1, 1)
    itemsTab.Font = Enum.Font.GothamBold
    itemsTab.TextSize = 12
    itemsTab.TextScaled = true
    itemsTab.Parent = tabFrame
    
    local allTab = Instance.new("TextButton")
    allTab.Text = "📊 ALL"
    allTab.Size = UDim2.new(0.23, 0, 1, 0)
    allTab.Position = UDim2.new(0.5, 0, 0, 0)
    allTab.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
    allTab.TextColor3 = Color3.new(1, 1, 1)
    allTab.Font = Enum.Font.GothamBold
    allTab.TextSize = 12
    allTab.TextScaled = true
    allTab.Parent = tabFrame
    
    local inventoryTab = Instance.new("TextButton")
    inventoryTab.Text = "🎒 INVENTORY"
    inventoryTab.Size = UDim2.new(0.23, 0, 1, 0)
    inventoryTab.Position = UDim2.new(0.75, 0, 0, 0)
    inventoryTab.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
    inventoryTab.TextColor3 = Color3.new(1, 1, 1)
    inventoryTab.Font = Enum.Font.GothamBold
    inventoryTab.TextSize = 10
    inventoryTab.TextScaled = true
    inventoryTab.Parent = tabFrame
    
    -- الإحصائيات
    local statsLabel = Instance.new("TextLabel")
    statsLabel.Name = "StatsLabel"
    statsLabel.Text = "Press EXTRACT to force extract all item codes!"
    statsLabel.Size = UDim2.new(0.95, 0, 0.05, 0)
    statsLabel.Position = UDim2.new(0.025, 0, 0.26, 0)
    statsLabel.BackgroundTransparency = 1
    statsLabel.TextColor3 = Color3.new(0, 1, 1)
    statsLabel.Font = Enum.Font.GothamBold
    statsLabel.TextSize = 12
    statsLabel.TextXAlignment = Enum.TextXAlignment.Center
    statsLabel.Parent = mainFrame
    
    -- منطقة النتائج
    local resultsFrame = Instance.new("ScrollingFrame")
    resultsFrame.Name = "ResultsFrame"
    resultsFrame.Size = UDim2.new(0.95, 0, 0.6, 0)
    resultsFrame.Position = UDim2.new(0.025, 0, 0.32, 0)
    resultsFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    resultsFrame.BackgroundTransparency = 0.1
    resultsFrame.BorderSizePixel = 0
    resultsFrame.ScrollBarThickness = 8
    resultsFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 150)
    resultsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    resultsFrame.Parent = mainFrame
    
    -- زر الإغلاق
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "✕"
    closeBtn.Size = UDim2.new(0.08, 0, 0.07, 0)
    closeBtn.Position = UDim2.new(0.92, 0, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.TextSize = 16
    closeBtn.Parent = mainFrame
    
    -- متغيرات
    local currentTab = "ALL"
    
    -- عرض النتائج
    function DISPLAY_EXTRACTED_CODES(tab)
        currentTab = tab
        resultsFrame:ClearAllChildren()
        
        local displayData = {}
        
        if tab == "TOOLS" then
            displayData = ITEM_CODE_DATABASE.TOOLS
        elseif tab == "ITEMS" then
            displayData = ITEM_CODE_DATABASE.ITEMS
        elseif tab == "INVENTORY" then
            -- دمج Backpack و Character
            displayData = {}
            for _, item in pairs(ITEM_CODE_DATABASE.ALL_CODES) do
                if item.Location:find("Backpack") or item.Location:find("Character") then
                    table.insert(displayData, item)
                end
            end
        else -- ALL
            displayData = ITEM_CODE_DATABASE.ALL_CODES
        end
        
        if #displayData == 0 then
            local noData = Instance.new("TextLabel")
            noData.Text = "No item codes extracted yet.\nPress EXTRACT ALL ITEM CODES NOW!"
            noData.Size = UDim2.new(0.9, 0, 0.2, 0)
            noData.Position = UDim2.new(0.05, 0, 0.4, 0)
            noData.BackgroundTransparency = 1
            noData.TextColor3 = Color3.new(1, 1, 0)
            noData.Font = Enum.Font.GothamBold
            noData.TextSize = 14
            noData.TextWrapped = true
            noData.TextXAlignment = Enum.TextXAlignment.Center
            noData.Parent = resultsFrame
            return
        end
        
        local yOffset = 5
        
        for i, itemData in ipairs(displayData) do
            -- إطار لكل Item/Tool
            local itemFrame = Instance.new("Frame")
            itemFrame.Name = "Item_" .. i
            itemFrame.Size = UDim2.new(0.94, 0, 0, 85)
            itemFrame.Position = UDim2.new(0.03, 0, 0, yOffset)
            itemFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            itemFrame.BackgroundTransparency = 0.2
            itemFrame.BorderSizePixel = 0
            itemFrame.Parent = resultsFrame
            
            -- اسم العنصر
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Text = (itemData.Type == "Tool" and "🛠️ " or "📦 ") .. itemData.Name
            nameLabel.Size = UDim2.new(0.7, 0, 0.2, 0)
            nameLabel.Position = UDim2.new(0.02, 0, 0.05, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.TextColor3 = Color3.new(1, 1, 1)
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextSize = 12
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.Parent = itemFrame
            
            -- النوع
            local typeLabel = Instance.new("TextLabel")
            typeLabel.Text = "Type: " .. itemData.Type .. (itemData.Class and " (" .. itemData.Class .. ")" or "")
            typeLabel.Size = UDim2.new(0.7, 0, 0.15, 0)
            typeLabel.Position = UDim2.new(0.02, 0, 0.25, 0)
            typeLabel.BackgroundTransparency = 1
            typeLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            typeLabel.Font = Enum.Font.Gotham
            typeLabel.TextSize = 10
            typeLabel.TextXAlignment = Enum.TextXAlignment.Left
            typeLabel.Parent = itemFrame
            
            -- إحصائيات الأكواد
            local codesLabel = Instance.new("TextLabel")
            codesLabel.Text = string.format("📜 Codes: %d total", itemData.TotalCodes)
            codesLabel.Size = UDim2.new(0.7, 0, 0.15, 0)
            codesLabel.Position = UDim2.new(0.02, 0, 0.4, 0)
            codesLabel.BackgroundTransparency = 1
            codesLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
            codesLabel.Font = Enum.Font.GothamBold
            codesLabel.TextSize = 11
            codesLabel.TextXAlignment = Enum.TextXAlignment.Left
            codesLabel.Parent = itemFrame
            
            -- تفاصيل الأكواد
            local detailsLabel = Instance.new("TextLabel")
            local detailsText = string.format("📝 Scripts: %d | 🧩 Modules: %d | 💻 Locals: %d | 📡 Remotes: %d",
                #itemData.Scripts, #itemData.Modules, #itemData.Locals, #itemData.Remotes)
            detailsLabel.Text = detailsText
            detailsLabel.Size = UDim2.new(0.7, 0, 0.15, 0)
            detailsLabel.Position = UDim2.new(0.02, 0, 0.55, 0)
            detailsLabel.BackgroundTransparency = 1
            detailsLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            detailsLabel.Font = Enum.Font.Gotham
            detailsLabel.TextSize = 9
            detailsLabel.TextXAlignment = Enum.TextXAlignment.Left
            detailsLabel.TextTruncate = Enum.TextTruncate.AtEnd
            detailsLabel.Parent = itemFrame
            
            -- الموقع المختصر
            local locLabel = Instance.new("TextLabel")
            local shortPath = itemData.Location
            if #shortPath > 40 then
                shortPath = "..." .. string.sub(shortPath, -40)
            end
            locLabel.Text = "📍 " .. shortPath
            locLabel.Size = UDim2.new(0.7, 0, 0.15, 0)
            locLabel.Position = UDim2.new(0.02, 0, 0.7, 0)
            locLabel.BackgroundTransparency = 1
            locLabel.TextColor3 = Color3.fromRGB(150, 150, 255)
            locLabel.Font = Enum.Font.Gotham
            locLabel.TextSize = 8
            locLabel.TextXAlignment = Enum.TextXAlignment.Left
            locLabel.TextTruncate = Enum.TextTruncate.AtEnd
            locLabel.Parent = itemFrame
            
            -- زر نسخ كل الأكواد
            local copyAllBtn = Instance.new("TextButton")
            copyAllBtn.Name = "CopyAll_" .. i
            copyAllBtn.Text = "📋 ALL CODES"
            copyAllBtn.Size = UDim2.new(0.3, 0, 0.4, 0)
            copyAllBtn.Position = UDim2.new(0.72, 0, 0.3, 0)
            copyAllBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
            copyAllBtn.TextColor3 = Color3.new(1, 1, 1)
            copyAllBtn.Font = Enum.Font.GothamBold
            copyAllBtn.TextSize = 10
            copyAllBtn.TextScaled = true
            copyAllBtn.Parent = itemFrame
            
            -- زر نسخ الإحصائيات فقط
            local copyStatsBtn = Instance.new("TextButton")
            copyStatsBtn.Text = "📊 STATS"
            copyStatsBtn.Size = UDim2.new(0.12, 0, 0.4, 0)
            copyStatsBtn.Position = UDim2.new(0.85, 0, 0.3, 0)
            copyStatsBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
            copyStatsBtn.TextColor3 = Color3.new(1, 1, 1)
            copyStatsBtn.Font = Enum.Font.GothamBold
            copyStatsBtn.TextSize = 9
            copyStatsBtn.TextScaled = true
            copyStatsBtn.Parent = itemFrame
            
            -- أحداث النسخ
            copyAllBtn.MouseButton1Click:Connect(function()
                local allCodesText = "🔥 ITEM/TOOL ALL CODES EXTRACTION\n"
                allCodesText = allCodesText .. string.rep("=", 50) .. "\n\n"
                allCodesText = allCodesText .. "🎯 Name: " .. itemData.Name .. "\n"
                allCodesText = allCodesText .. "📁 Type: " .. itemData.Type .. "\n"
                if itemData.Class then
                    allCodesText = allCodesText .. "🏷️ Class: " .. itemData.Class .. "\n"
                end
                allCodesText = allCodesText .. "📍 Location: " .. itemData.Location .. "\n"
                allCodesText = allCodesText .. string.format("📊 Total Codes: %d\n", itemData.TotalCodes)
                allCodesText = allCodesText .. string.rep("-", 50) .. "\n\n"
                
                -- إضافة كل الأكواد
                if itemData.AllCodes and itemData.AllCodes ~= "" then
                    allCodesText = allCodesText .. itemData.AllCodes
                else
                    allCodesText = allCodesText .. "No source codes found in this item.\n"
                end
                
                allCodesText = allCodesText .. string.rep("=", 50) .. "\n"
                allCodesText = allCodesText .. "✅ Extraction complete - All codes from: " .. itemData.Name
                
                -- عرض للنسخ
                SHOW_COPY_WINDOW("ALL CODES: " .. itemData.Name, allCodesText)
            end)
            
            copyStatsBtn.MouseButton1Click:Connect(function()
                local statsText = "📊 ITEM/TOOL CODE STATISTICS\n"
                statsText = statsText .. string.rep("=", 40) .. "\n\n"
                statsText = statsText .. "Name: " .. itemData.Name .. "\n"
                statsText = statsText .. "Type: " .. itemData.Type .. "\n"
                if itemData.Class then
                    statsText = statsText .. "Class: " .. itemData.Class .. "\n"
                end
                statsText = statsText .. "Location: " .. itemData.Location .. "\n\n"
                
                statsText = statsText .. "📊 CODE STATISTICS:\n"
                statsText = statsText .. string.rep("-", 30) .. "\n"
                statsText = statsText .. "• Scripts: " .. #itemData.Scripts .. "\n"
                statsText = statsText .. "• Modules: " .. #itemData.Modules .. "\n"
                statsText = statsText .. "• LocalScripts: " .. #itemData.Locals .. "\n"
                statsText = statsText .. "• RemoteEvents/Functions: " .. #itemData.Remotes .. "\n"
                statsText = statsText .. "• Total Codes: " .. itemData.TotalCodes .. "\n\n"
                
                -- أمثلة من الأكواد (الـ 3 الأولى)
                if #itemData.Scripts > 0 then
                    statsText = statsText .. "📝 Example Scripts:\n"
                    for j = 1, math.min(3, #itemData.Scripts) do
                        local script = itemData.Scripts[j]
                        local firstLine = string.match(script.Source, "[^\n]+") or ""
                        if #firstLine > 50 then firstLine = string.sub(firstLine, 1, 50) .. "..." end
                        statsText = statsText .. j .. ". " .. script.Name .. ": " .. firstLine .. "\n"
                    end
                end
                
                SHOW_COPY_WINDOW("STATS: " .. itemData.Name, statsText)
            end)
            
            yOffset = yOffset + 90
        end
        
        -- تحديث الإحصائيات
        statsLabel.Text = string.format(
            "🔥 Showing: %d %s | Total Codes: %d",
            #displayData, 
            tab:lower(),
            ITEM_CODE_DATABASE.TOTAL_EXTRACTED
        )
    end
    
    -- نافذة النسخ
    function SHOW_COPY_WINDOW(title, text)
        local copyGui = Instance.new("ScreenGui")
        copyGui.Parent = localPlayer.PlayerGui
        
        local copyFrame = Instance.new("Frame")
        copyFrame.Size = UDim2.new(0.95, 0, 0.85, 0)
        copyFrame.Position = UDim2.new(0.025, 0, 0.075, 0)
        copyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
        copyFrame.Parent = copyGui
        
        local copyTitle = Instance.new("TextLabel")
        copyTitle.Text = "📋 " .. title
        copyTitle.Size = UDim2.new(0.9, 0, 0.06, 0)
        copyTitle.Position = UDim2.new(0.05, 0, 0.02, 0)
        copyTitle.BackgroundTransparency = 1
        copyTitle.TextColor3 = Color3.new(1, 1, 1)
        copyTitle.Font = Enum.Font.GothamBlack
        copyTitle.TextSize = 14
        copyTitle.TextXAlignment = Enum.TextXAlignment.Center
        copyTitle.Parent = copyFrame
        
        local copyBox = Instance.new("TextBox")
        copyBox.Text = text
        copyBox.Size = UDim2.new(0.9, 0, 0.8, 0)
        copyBox.Position = UDim2.new(0.05, 0, 0.1, 0)
        copyBox.MultiLine = true
        copyBox.TextWrapped = false
        copyBox.ClearTextOnFocus = false
        copyBox.BackgroundTransparency = 1
        copyBox.TextColor3 = Color3.new(0, 1, 0)
        copyBox.Font = Enum.Font.Code
        copyBox.TextSize = 11
        copyBox.TextXAlignment = Enum.TextXAlignment.Left
        copyBox.TextYAlignment = Enum.TextYAlignment.Top
        copyBox.Parent = copyFrame
        
        -- تحديد النص للنسخ
        copyBox:CaptureFocus()
        copyBox.SelectionStart = 1
        copyBox.CursorPosition = #text
        
        local closeBtn = Instance.new("TextButton")
        closeBtn.Text = "✓ TEXT SELECTED - COPY NOW"
        closeBtn.Size = UDim2.new(0.9, 0, 0.07, 0)
        closeBtn.Position = UDim2.new(0.05, 0, 0.93, 0)
        closeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        closeBtn.TextColor3 = Color3.new(1, 1, 1)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.Parent = copyFrame
        
        closeBtn.MouseButton1Click:Connect(function()
            copyGui:Destroy()
        end)
    end
    
    -- أحداث التبويبات
    toolsTab.MouseButton1Click:Connect(function()
        toolsTab.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        itemsTab.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        allTab.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
        inventoryTab.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
        DISPLAY_EXTRACTED_CODES("TOOLS")
    end)
    
    itemsTab.MouseButton1Click:Connect(function()
        toolsTab.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        itemsTab.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
        allTab.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
        inventoryTab.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
        DISPLAY_EXTRACTED_CODES("ITEMS")
    end)
    
    allTab.MouseButton1Click:Connect(function()
        toolsTab.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        itemsTab.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        allTab.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
        inventoryTab.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
        DISPLAY_EXTRACTED_CODES("ALL")
    end)
    
    inventoryTab.MouseButton1Click:Connect(function()
        toolsTab.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        itemsTab.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        allTab.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
        inventoryTab.BackgroundColor3 = Color3.fromRGB(200, 100, 200)
        DISPLAY_EXTRACTED_CODES("INVENTORY")
    end)
    
    -- حدث الاستخراج القسري
    extractBtn.MouseButton1Click:Connect(function()
        extractBtn.Text = "⏳ FORCE EXTRACTING ALL CODES..."
        extractBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        statsLabel.Text = "🔥 Forcing extraction of ALL codes from ALL items and tools..."
        
        task.spawn(function()
            FORCE_EXTRACT_ALL_CODES()
            DISPLAY_EXTRACTED_CODES(currentTab)
            
            extractBtn.Text = "✅ EXTRACTION COMPLETE!"
            extractBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            
            task.wait(2)
            extractBtn.Text = "🔥 EXTRACT ALL ITEM CODES NOW!"
            extractBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        end)
    end)
    
    -- حدث الإغلاق
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    -- الاستخراج التلقائي الأولي
    task.spawn(function()
        wait(1)
        extractBtn.Text = "⏳ AUTO EXTRACTING..."
        FORCE_EXTRACT_ALL_CODES()
        DISPLAY_EXTRACTED_CODES("ALL")
        allTab.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
        extractBtn.Text = "🔥 EXTRACT ALL ITEM CODES NOW!"
        extractBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    end)
    
    return gui
end

-- ============================================
-- 🚀 التشغيل الفوري
-- ============================================

CREATE_ITEM_CODE_EXTRACTOR_UI()

print("\n" .. string.rep("🔥", 70))
print("🔥 ITEM/TOOL CODE FORCE EXTRACTOR LOADED!")
print("⚡ Force Extracts ALL Lua codes from ALL items and tools")
print("📱 Mobile Interface Ready")
print("✨ Features:")
print("   • EXTRACT ALL ITEM CODES NOW! - one click force extraction")
print("   • Extracts ALL Lua codes from Tools, Items, Accessories")
print("   • Scans Backpack, Character, ReplicatedStorage, Workspace")
print("   • Shows Scripts, Modules, LocalScripts, RemoteEvents")
print("   • Two copy buttons: 📋 ALL CODES and 📊 STATS")
print("   • Categorized display (Tools, Items, All, Inventory)")
print(string.rep("🔥", 70))

print("\n🎯 What it extracts:")
print("   1. ALL Script codes from Tools and Items")
print("   2. ALL ModuleScript codes")
print("   3. ALL LocalScript codes") 
print("   4. ALL RemoteEvents/Functions")
print("   5. StringValues with Lua code")

print("\n📝 Usage:")
print("   1. Press 🔥 EXTRACT ALL ITEM CODES NOW! button")
print("   2. Wait for force extraction to complete")
print("   3. Select tab (Tools, Items, All, Inventory)")
print("   4. Press 📋 ALL CODES to copy ALL codes from an item")
print("   5. Press 📊 STATS to copy code statistics")
print("   6. Copy text from phone")
