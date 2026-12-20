local AceGUI = LibStub("AceGUI-3.0")
local widgetContainer = ""
local widgetEvent = ""
local widgetGroup = ""
local drawWidget1 = ""
local sortIndex = 0
local sortDir = true
local frameShown = false
local L = LibStub("AceLocale-3.0"):GetLocale("PBL")

local scroll
local tabContainer
local charInput, guidInput, catDrp, reaDrp, claDrp, notesInput
local searchInput
local banlistRowsGroup
local banlistSearchText = ""
local activeFrame

local function safecall(func, ...)
	if func then
		return xpcall(func, geterrorhandler, ...)
	end
end

-- Custom layout is registered once at load time (was re-registered on every show).
AceGUI:RegisterLayout("Custom_Layout", function(content, children)
	if children[1] then
		children[1].frame:Show()
		children[1].frame:SetPoint("TOPRIGHT", content, 40, 28)
	end
	if children[2] then
		children[2]:SetWidth(content:GetWidth() or 0)
		children[2]:SetHeight(content:GetHeight() or 0)
		children[2].frame:ClearAllPoints()
		children[2].frame:SetAllPoints(content)
		children[2].frame:Show()
		safecall(content.obj.LayoutFinished, content.obj, nil, children[2].frame:GetHeight())
	end
end)

local CLASS_COLOR_MAP = {
    UNSPECIFIED = {0.62, 0.62, 0.62},
    DEATHKNIGHT = {0.77, 0.12, 0.23},
    DEMONHUNTER = {0.64, 0.19, 0.79},
    DRUID = {1.00, 0.49, 0.04},
    HUNTER = {0.67, 0.83, 0.45},
    MAGE = {0.25, 0.78, 0.92},
    MONK = {0.00, 1.00, 0.59},
    PALADIN = {0.96, 0.55, 0.73},
    PRIEST = {1, 1, 1},
    ROGUE = {1.00, 0.96, 0.41},
    SHAMAN = {0.00, 0.44, 0.87},
    WARLOCK = {0.53, 0.53, 0.93},
    WARRIOR = {0.78, 0.61, 0.43},
    EVOKER = {0.20, 0.58, 0.50},
}

local CREDITS_DATA = {
    authors = {
        {name = "|cffFFFFFFXyløns|r @ Quel'Thalas (US)", role = "Author"},
        {name = "|cffFFF468Theomel|r @ Quel'Thalas (US)", role = "Contributor"},
        {name = "|cffAAD372Ayr|r @ Proudmoore (US)", role = "Contributor / Maintainer"},
    },
    translators = {
        {name = "|cff3FC7EBKauto|r @ Quel'Thalas (US)", role = "Spanish"},
        {name = "SkylineHero @ Curseforge", role = "German"},
        {name = "Shingty @ NGA", role = "Chinese"},
    },
    other = {
        {name = "|cffA330C9Делюбовь|r @ Howling Fjord (RU)"},
        {name = "Pantyphoon @ Curseforge", role = "Suggested the chat filter feature."},
        {name = "<Paradøx> (Ragnaros-US)", role = "Tester"},
        {name = "<Incarnate> (Ragnaros-US)", role = "Tester"},
        {name = "<Born To Wipe> (Quel'Thalas-US)", role = "Tester"},
    },
}

local function creditsCreateString(v)
    local str = v.name
    if v.role then
        str = str .. " - |cffFEC1C0" .. v.role .. "|r"
    end
    return str
end

-- --------------------
-- Widgets
-- --------------------

function PBL:refreshWidgetCore()
	self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)
end

function PBL:refreshWidget(container, event, group)
    if(container ~= "") then
        container:ReleaseChildren()
        if group == "tab1" then
            drawWidget1(container)
        end
    end
end

function PBL:createLabel(text,width,colorR, colorG, colorB)
    local label = AceGUI:Create("Label")
    label:SetText(text)
    label:SetColor(colorR, colorG, colorB)
    label:SetRelativeWidth(width)
    return label;
end

function PBL:createNameLabel(data, width, colorR, colorG, colorB)
		local intLabel = AceGUI:Create("InteractiveLabel")
		local fullName = data.name .. "-" .. data.realm

		intLabel:SetText(fullName)
		intLabel:SetColor(colorR, colorG, colorB)
		intLabel:SetRelativeWidth(width)
		intLabel:SetHighlight(0.5, 0.5, 0.5, 0)

		intLabel:SetCallback("OnClick", function()
				local exist, i = isbanned(PBL.db.global.blackList, fullName, data.guid)
				if exist then
					local v = PBL.db.global.blackList[i]
					PBL:ChangeTabs("tab2")
					PBL:EditMode(v)
				end
		end)

		return intLabel
end

function PBL:createHeading(text)
    local heading = AceGUI:Create("Heading")
    heading:SetText(text)
    heading:SetFullWidth(true)
    return heading;
end

function PBL:createImg(file)
    local img = AceGUI:Create("Icon")
		img:SetImage(file)
		img:SetImageSize(50,50)
    img:SetFullWidth(false)
    return img;
end

function PBL:createDropdown(opts, label, width)
    local drop = AceGUI:Create("Dropdown")
    drop:SetList(opts)
    drop:SetRelativeWidth(width)
    drop:SetValue(1)
    drop:SetLabel(label)
    return drop;
end

function PBL:createInput(label, width)
		local input = AceGUI:Create("EditBox")
		input:SetRelativeWidth(width)
		input:SetLabel(label)

		return input;
end

function PBL:createRmvBtn(text,fullname,guid,width)
    local btn = AceGUI:Create("Button")
    btn:SetText(text)
    btn:SetRelativeWidth(width)
    btn:SetCallback("OnClick", function()
        local exist, i = isbanned(PBL.db.global.blackList, fullname, guid)
        if exist then
            PBL:rmvfromlist(fullname, i)
        end
        self:refreshWidgetCore()
    end)
    return btn;
end

function PBL:createSimpleGrp(width)
    local smpGrp = AceGUI:Create("SimpleGroup");
    smpGrp:SetRelativeWidth(width)

    return smpGrp;
end

function PBL:createBtn(name,text,width)
    local btn = AceGUI:Create("Button")
    btn:SetText(text)
    btn:SetRelativeWidth(width)
    if(name == "delBtn") then
        btn:SetDisabled(true)
    end
    if(name == "addBtn" or name == "rmvBtn" ) then
        btn:SetCallback("OnClick",
            function()
                if(name == "addBtn") then
                    local enteredName = charInput:GetText()
                    local classToken = PBL.CLASS_TOKENS[claDrp:GetValue()] or "UNSPECIFIED"
                    local reavalue = reaDrp:GetValue()
                    local catvalue = catDrp:GetValue()
                    local note = notesInput:GetText()
                    local guidValue = guidInput:GetText()
                    local partname = {strsplit("-", enteredName)}
                    if partname[1] == nil or partname[2] == nil then
                        PBL:Print(L["Incorrect name format (name-realm)"])
                    else
                        PBL:addBlacklistEntry(partname[1], partname[2], classToken, catvalue, reavalue, note, guidValue)
                        self:refreshWidgetCore()
                        PBL:ChangeTabs("tab1")
                    end
                end
            end)
    else
    	if(name == "nameBtn" or name == "classBtn" or name == "guidBtn" or name == "catBtn" or name == "reaBtn" or name=="noteBtn" or name=="delBtn") then
    		btn:SetCallback("OnClick",
    		function()
                if(name == "nameBtn") then
                	if sortIndex ~= 0 then
                		sortDir = true
                	else
                		sortDir = not sortDir
                	end
                	sortIndex = 0;
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)

                elseif(name == "classBtn") then
                	if sortIndex ~= 1 then
                		sortDir = true
                	else
                		sortDir = not sortDir
                	end
                    sortIndex = 1;
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)

                elseif(name == "guidBtn") then
                	if sortIndex ~= 2 then
                		sortDir = true
                	else
                		sortDir = not sortDir
                	end
                    sortIndex = 2;
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)

                elseif(name == "catBtn") then
                	if sortIndex ~= 3 then
                		sortDir = true
                	else
                		sortDir = not sortDir
                	end
                    sortIndex = 3;
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)

                elseif(name == "reaBtn") then
                	if sortIndex ~= 4 then
                		sortDir = true
                	else
                		sortDir = not sortDir
                	end
                    sortIndex = 4;
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)
                elseif(name == "noteBtn") then
                	if sortIndex ~= 5 then
                		sortDir = true
                	else
                		sortDir = not sortDir
                	end
                    sortIndex = 5;
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)
                elseif(name =="delBtn") then
                    self:clearlist()
                    self:refreshWidget(widgetContainer,widgetEvent,widgetGroup)
                end

            end)
    	end
    end
    return btn;
end

function PBL:ChangeTabs(tab)
	tabContainer:SelectTab(tab)
end

function PBL:closeFrame()
	if activeFrame then
		activeFrame:Hide()
	end
end

function PBL:EditMode(data)
	local classIdx = getClassIndex(PBL.CLASS_TOKENS, data.classFile)
	if classIdx == 0 then classIdx = 1 end
	charInput:SetText(data.name .. "-" .. data.realm)
	guidInput:SetText(data.guid or "")
	catDrp:SetValue(tonumber(data.catIdx))
	reaDrp:SetValue(tonumber(data.reaIdx))
	claDrp:SetValue(tonumber(classIdx))
	notesInput:SetText(data.note)
end

-- --------------------
-- Widget Functions
-- --------------------

-- --------------------
-- UI
-- --------------------

-- Create the frame container
function PBL:showFrame()

		-- BAN LIST
    -- Returns the blacklist keys that match the current search text.
    -- Matches raw fields plus Chinese pinyin (full + first letters) so that
    -- e.g. "swqs" or "siwangqishi" both find an entry labelled 死亡骑士.
    local function getFilteredKeys()
        local needle = banlistSearchText:lower()
        local matched = {}
        local toPinyin = PBL.Pinyin and PBL.Pinyin.ToSearchText
        for key, v in pairs(PBL.db.global.blackList) do
            local fields = {
                v.name or "", v.realm or "", v.guid or "", v.note or "",
                v.classFile or "", L[v.classFile] or "",
                PBL.db.profile.categories[tonumber(v.catIdx)] or "",
                PBL.db.profile.reasons[tonumber(v.reaIdx)] or "",
            }
            local searchable = table.concat(fields, " "):lower()
            if toPinyin then
                -- Add pinyin forms for every textual field.
                for i = 1, #fields do
                    local py = toPinyin(fields[i])
                    if py ~= "" then
                        searchable = searchable .. " " .. py
                    end
                end
            end
            if needle == "" or searchable:find(needle, 1, true) then
                matched[key] = true
            end
        end

        local keys = {}
        for key in pairs(PBL.db.global.blackList) do
            if matched[key] then keys[#keys + 1] = key end
        end
        return keys
    end

    -- Draws only the list rows into the given container (used by search + sort + refresh).
    local function drawBanlistRows(container)
        container:ReleaseChildren()

        -- createBtn receives (name,text,RelativeWidth)
        local nameBtn = PBL:createBtn("nameBtn",L["NAME"],0.20)
        local classBtn = PBL:createBtn("classBtn",L["CLASS"],0.08)
        local guidBtn = PBL:createBtn("guidBtn",L["GUID"],0.20)
        local catBtn = PBL:createBtn("catBtn",L["CAT"],0.08)
        local reaBtn = PBL:createBtn("reaBtn",L["ISSUE"],0.08)
        local noteBtn = PBL:createBtn("noteBtn",L["NOTE"],0.20)
        local delBtn = PBL:createBtn("delBtn","",0.08)

        container:AddChild(nameBtn)
        container:AddChild(classBtn)
        container:AddChild(guidBtn)
        container:AddChild(catBtn)
        container:AddChild(reaBtn)
        container:AddChild(noteBtn)
        container:AddChild(delBtn)

        local keys = getFilteredKeys()
        table.sort(keys, function(a, b)
            local av, bv = PBL.db.global.blackList[a], PBL.db.global.blackList[b]
            local field
            if sortIndex == 0 then field = "name"
            elseif sortIndex == 1 then field = "classFile"
            elseif sortIndex == 2 then field = "guid"
            elseif sortIndex == 3 then field = "catIdx"
            elseif sortIndex == 4 then field = "reaIdx"
            else field = "note" end
            local aa, bb = av[field] or "", bv[field] or ""
            if sortDir then return aa < bb else return aa > bb end
        end)

        for _, k in ipairs(keys) do
            local v = PBL.db.global.blackList[k]

            local colorAux = PBL:setClassColor(v.classFile)
            local localizedClass = L[v.classFile] or v.classFile

            local nameLabel = PBL:createNameLabel(v, 0.20, colorAux[1], colorAux[2], colorAux[3])
            container:AddChild(nameLabel)

            local classLabel = AceGUI:Create("InteractiveLabel")
            classLabel:SetText(localizedClass)
            classLabel:SetColor(colorAux[1], colorAux[2], colorAux[3])
            classLabel:SetRelativeWidth(0.08)
            classLabel:SetHighlight(0.5,0.5,0.5,0)
            container:AddChild(classLabel)

            local guidLabel = PBL:createLabel(v.guid or "-",0.20,colorAux[1],colorAux[2],colorAux[3])
            container:AddChild(guidLabel)

            local catLabel = PBL:createLabel(PBL.db.profile.categories[tonumber(v.catIdx)] or "-",0.08,colorAux[1],colorAux[2],colorAux[3])
            container:AddChild(catLabel)

            local reaLabel = PBL:createLabel(PBL.db.profile.reasons[tonumber(v.reaIdx)] or "-",0.08,colorAux[1],colorAux[2],colorAux[3])
            container:AddChild(reaLabel)

            local noteLabel = PBL:createLabel(v.note or "",0.20,colorAux[1],colorAux[2],colorAux[3])
            container:AddChild(noteLabel)

            local rmvBtn = PBL:createRmvBtn("X",v.name.."-"..v.realm,v.guid,0.08)
            container:AddChild(rmvBtn)
        end

        -- Adding children only re-lays out this inner group, not the parent
        -- ScrollFrame. Force the scroll frame to recompute its content height so
        -- the scrollbar/wheel are correct on the first draw and after tab switches.
        if scroll then
            scroll:DoLayout()
        end
    end

    local DrawGroup1 = function (container)
        scroll = AceGUI:Create("ScrollFrame")
        scroll:SetFullWidth(true)
        scroll:SetFullHeight(true)
        scroll:SetLayout("Flow")
        container:AddChild(scroll)

        local heading = PBL:createHeading(L["BAN LIST"])
        scroll:AddChild(heading)

        -- Search box: lives outside the rows container so typing never steals focus.
        searchInput = AceGUI:Create("EditBox")
        searchInput:SetRelativeWidth(0.5)
        searchInput:SetLabel(L["SEARCH"])
        searchInput:SetText(banlistSearchText)
        searchInput:SetCallback("OnTextChanged", function(_, _, text)
            banlistSearchText = text or ""
            if banlistRowsGroup then
                drawBanlistRows(banlistRowsGroup)
            end
        end)
        searchInput.editbox:SetScript("OnEscapePressed", function()
            searchInput.editbox:ClearFocus()
            PBL:closeFrame()
        end)
        scroll:AddChild(searchInput)

        -- Rows container holds the column buttons and the filtered entries,
        -- so refreshing rows never destroys the search box or its focus.
        banlistRowsGroup = AceGUI:Create("SimpleGroup")
        banlistRowsGroup:SetFullWidth(true)
        banlistRowsGroup:SetLayout("Flow")
        scroll:AddChild(banlistRowsGroup)
        drawBanlistRows(banlistRowsGroup)
    end

		-- ADD/EDIT BANS
		local DrawGroup2 = function (container)
        -- createImg receives (path, size, fullWidth)
        --local logo = self:createImg("Interface\\AddOns\\PersonalBlacklist\\media\\___newIcon.blp")
        --container:AddChild(logo);

        scroll = AceGUI:Create("ScrollFrame")
        scroll:SetFullWidth(true)
        scroll:SetFullHeight(true)
        scroll:SetLayout("List")

        container:AddChild(scroll);

        local topHeading = self:createHeading(L["Add New Player"])
        scroll:AddChild(topHeading)

				-- GROUPS
				local playerGroup = AceGUI:Create("InlineGroup")
				playerGroup:SetTitle(L["Player Info"])
				playerGroup:SetFullWidth(true)
				playerGroup:SetLayout("Flow")

				local reasonGroup = AceGUI:Create("InlineGroup")
				reasonGroup:SetTitle(L["Ban Reason"])
				reasonGroup:SetFullWidth(true)
				reasonGroup:SetLayout("Flow")

        -- createHeader control (input & dropdowns)
        charInput = self:createInput(L["NAME (Name-Realm)"], 0.26)
        guidInput = self:createInput(L["GUID (optional)"], 0.26)

        local addBtn = self:createBtn("addBtn",L["ADD"],0.12);
        --local empS = self:createSimpleGrp(1)

        -- createDropdown receives (listOfOptions, label, width)
        catDrp = self:createDropdown(self.db.profile.categories, L["CATEGORY"], 0.18);
        reaDrp = self:createDropdown(self.db.profile.reasons, L["REASON"], 0.18);
        claDrp = self:createDropdown(self.db.profile.classes, L["CLASS"], 0.14);

				scroll:AddChild(playerGroup)
        playerGroup:AddChild(charInput);
				playerGroup:AddChild(claDrp);
				playerGroup:AddChild(guidInput);
        --scroll:AddChild(empS);

				local guidHintBox = AceGUI:Create("EditBox")
				guidHintBox:SetText(L["GUID_HINT_CMD"])
				guidHintBox:SetRelativeWidth(0.66)
				guidHintBox:SetLabel("")
				guidHintBox.editbox:SetTextColor(0.5, 0.5, 0.5)
				guidHintBox.editbox:SetFontObject(GameFontHighlightSmall)
				guidHintBox.editbox:SetHeight(20)
				guidHintBox.editbox:SetScript("OnChar", function(self) end)
				guidHintBox.editbox:SetScript("OnMouseUp", function(self) self:HighlightText() end)
				scroll:AddChild(guidHintBox)

				scroll:AddChild(reasonGroup)
        reasonGroup:AddChild(catDrp)
        reasonGroup:AddChild(reaDrp)

				-- Notes Section
				notesInput = self:createInput(L["NOTE"], 0.36)
				reasonGroup:AddChild(notesInput);

				scroll:AddChild(addBtn);
    end

		-- CREDITS
		local DrawGroup3 = function (container)
        local heading = self:createHeading(L["CREDITS"])
        container:AddChild(heading)

				local credGroup = AceGUI:Create("InlineGroup")
				credGroup:SetTitle("Thank You!")
				credGroup:SetFullWidth(true)
				credGroup:SetLayout("Flow")

				local thanks = self:createLabel("Thank you to everyone who has contributed to this addon over the years. If you feel like you've made\na significant contribution to this addon and your name is missing, please reach out!",1,1,1,1)
				credGroup:AddChild(thanks)

				-- Developers

				local devGroup = AceGUI:Create("InlineGroup")
				devGroup:SetTitle(L["Developers"])
				devGroup:SetFullWidth(true)
				devGroup:SetLayout("Flow")
				container:AddChild(devGroup)

				for k, v in ipairs(CREDITS_DATA.authors) do
					local temp = self:createLabel(creditsCreateString(v), 1, 1, 1, 1)
					devGroup:AddChild(temp)
				end

				-- Translators

				local locGroup = AceGUI:Create("InlineGroup")
				locGroup:SetTitle(L["Translators"])
				locGroup:SetFullWidth(true)
				locGroup:SetLayout("Flow")
				container:AddChild(locGroup)

				for k, v in ipairs(CREDITS_DATA.translators) do
					local tempLabel = self:createLabel(creditsCreateString(v), 1, 1, 1, 1)
					locGroup:AddChild(tempLabel)
				end

				-- Special Thanks

				local otherGroup = AceGUI:Create("InlineGroup")
				otherGroup:SetTitle(L["Special Thanks"])
				otherGroup:SetFullWidth(true)
				otherGroup:SetLayout("Flow")
				container:AddChild(otherGroup)

				for k, v in ipairs(CREDITS_DATA.other) do
					local tempLabel = self:createLabel(creditsCreateString(v), 1, 1, 1, 1)
					otherGroup:AddChild(tempLabel)
				end
    end

    local SelectGroup = function (container, event, group)

        widgetContainer = container
        widgetEvent = event
        widgetGroup = group

        container:ReleaseChildren()

        if group == "tab1" then
           DrawGroup1(container)
        elseif group == "tab2" then
           DrawGroup2(container)
				elseif group == "tab3" then
					 DrawGroup3(container)
        end

    end

    if frameShown then
        return
    end

		frameShown = true

		local frame = AceGUI:Create("Frame")
		frame:SetTitle("Personal Blacklist (PBL) - v4.0.0")
		frame:SetWidth(900)
		frame:SetHeight(500)
		frame:SetCallback("OnClose",
				function(widget)
						widget.frame:SetScript("OnKeyDown", nil)
						widget.frame:EnableKeyboard(false)
						activeFrame = nil
						AceGUI:Release(widget)
						frameShown = false
				end)
		activeFrame = frame
		frame:SetLayout("Custom_Layout")

		-- ESC closes the window. SetPropagateKeyboardInput(true) keeps other
		-- keybinds working while the frame is keyboard-enabled.
		frame.frame:EnableKeyboard(true)
		frame.frame:SetPropagateKeyboardInput(true)
		frame.frame:SetScript("OnKeyDown", function(self, key)
				if key == "ESCAPE" then
						PBL:closeFrame()
				end
		end)

		tabContainer = AceGUI:Create("TabGroup")

		-- Keep the TabGroup at the size assigned by Custom_Layout. Without this,
		-- its auto-height grows on every tab switch (LayoutFinished -> SetHeight),
		-- which makes the inner ScrollFrame's view taller than its content and
		-- hides the scrollbar / disables the mouse wheel.
		tabContainer:SetAutoAdjustHeight(false)
		tabContainer:SetLayout("Flow")

		tabContainer:SetTabs({{value="tab1",text=L["Ban List"]},{value="tab2",text=L["Add/Edit"]},{value="tab3",text=L["Credits"]}})

		tabContainer:SetCallback("OnGroupSelected", SelectGroup)
		tabContainer:SelectTab("tab1")
		local logo = self:createImg("Interface\\AddOns\\PersonalBlacklist\\media\\iconMx256.blp");
		frame:AddChild(logo);
		frame:AddChild(tabContainer)

    drawWidget1 = DrawGroup1;

--		function PBL:ChangeTabs(tab)
--			tabContainer:SelectTab(tab)
--		end


end

function PBL:setClassColor(class)
    return CLASS_COLOR_MAP[class] or {0.62, 0.62, 0.62}
end

function PBL:getKeysSortedByValue(tbl, sortFunction, value)
	local keys = {}
	for key in pairs(tbl) do
		table.insert(keys, key)
	end
    if value == 0 then
        table.sort(keys, function(a, b)
            return sortFunction(tbl[a].name, tbl[b].name)
        end)
	elseif value == 1 then
		table.sort(keys, function(a, b)
			return sortFunction(tbl[a].classFile, tbl[b].classFile)
        end)
    elseif value == 2 then
		table.sort(keys, function(a, b)
			return sortFunction(tbl[a].guid or "", tbl[b].guid or "")
        end)
    elseif value == 3 then
		table.sort(keys, function(a, b)
			return sortFunction(tbl[a].catIdx, tbl[b].catIdx)
        end)
    elseif value == 4 then
        table.sort(keys, function(a, b)
            return sortFunction(tbl[a].reaIdx, tbl[b].reaIdx)
        end)
    elseif value == 5 then
        table.sort(keys, function(a, b)
            return sortFunction(tbl[a].note or "", tbl[b].note or "")
        end)
    end
  	return keys
end