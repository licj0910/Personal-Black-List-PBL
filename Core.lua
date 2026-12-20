PBL = LibStub("AceAddon-3.0"):NewAddon("Personal Black List", "AceConsole-3.0", "AceEvent-3.0", "AceComm-3.0")
local GLDataBroker = LibStub("LibDataBroker-1.1"):NewDataObject("PBL", {
    type = "data source",
    text = "PBL",
    icon = "Interface\\AddOns\\PersonalBlacklist\\media\\___newIcon.blp",
    OnTooltipShow = function(tooltip)
          tooltip:SetText("Personal Blacklist")
          tooltip:AddLine("Ban List", 1, 1, 1)
          tooltip:Show()
     end,
    OnClick = function() PBL:showFrame() end,

})
local icon = LibStub("LibDBIcon-1.0")
local L = LibStub("AceLocale-3.0"):GetLocale("PBL")

-- Canonical class tokens (order must match defaults.profile.classes / L entries).
PBL.CLASS_TOKENS = {
    "UNSPECIFIED", "DEATHKNIGHT", "DEMONHUNTER", "DRUID", "HUNTER", "MAGE",
    "MONK", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR", "EVOKER",
}

local classTokenLookup = {}
for _, token in ipairs(PBL.CLASS_TOKENS) do
    classTokenLookup[token] = true
end

local function getNormalizedRealm()
    return GetNormalizedRealmName() or (GetRealmName():gsub(" ", ""))
end

-- Converts legacy localized class values to canonical tokens on load.
local function normalizeClassToken(value)
    if not value or value == "" then return "UNSPECIFIED" end
    local upper = strupper(value)
    if classTokenLookup[upper] then return upper end
    if PBL.db then
        for i, localized in ipairs(PBL.db.profile.classes) do
            if value == localized then
                return PBL.CLASS_TOKENS[i] or "UNSPECIFIED"
            end
        end
    end
    return "UNSPECIFIED"
end

local defaults = {
    global = {
        banlist = {},
        blackList = {}
    },
    profile= {
        classes={
            L["UNSPECIFIED"],
            L["DEATHKNIGHT"],
            L["DEMONHUNTER"],
            L["DRUID"],
            L["HUNTER"],
            L["MAGE"],
            L["MONK"],
            L["PALADIN"],
            L["PRIEST"],
            L["ROGUE"],
            L["SHAMAN"],
            L["WARLOCK"],
            L["WARRIOR"],
            L["EVOKER"],
        },
        categories={
            L["dropDownAll"],
            L["dropDownGuild"],
            L["dropDownRaid"],
            L["dropDownMythic"],
            L["dropDownPvP"],
            L["dropDownWorld"]
        },
        reasons={
            L["dropDownAll"],
            L["dropDownQuit"],
            L["dropDownToxic"],
            L["dropDownBadDPS"],
            L["dropDownBadHeal"],
            L["dropDownBadTank"],
            L["dropDownBadPlayer"],
            L["dropDownAFK"],
            L["dropDownNinja"],
            L["dropDownSpam"],
            L["dropDownScam"],
            L["dropDownRac"]
        },
        minimap = { hide = false, },
        chatfilter = { disabled = true, },
        ShowAlert = {
            ["LeaveAlert"] = false,
            ["count"] = 0,
            ["onparty"] = {},
        },

    }
}

-- --------------------------------------------------------------------------
-- Create Ban Item
-- --------------------------------------------------------------------------
-- Create item to add to blacklist.
-- TODO: Refactor to potentially use a class instead of a table.
--       Potentially move to Utils.lua
-- --------------------------------------------------------------------------

function createBanItem(name,realm,classFile,category,reason,pnote,guid)
    local unitobjtoban = {
        name = strupper(name),
        realm = strupper(realm),
        classFile = strupper(classFile),
        catIdx = tonumber(category),
        reaIdx = tonumber(reason),
        guid = guid,
        note = ""
    }

    if not pnote or pnote == "" then
      unitobjtoban.note = "N/A"
    else
      unitobjtoban.note = pnote
    end

    return unitobjtoban
end

-- --------------------------------------------------------------------------
-- General Addon Structure
-- --------------------------------------------------------------------------
-- OnInitialize, etc.
-- --------------------------------------------------------------------------

function PBL:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("PBLDB", defaults, true)

    -- Migrate legacy localized classFile values to canonical tokens.
    for _, entry in ipairs(self.db.global.blackList) do
        entry.classFile = normalizeClassToken(entry.classFile)
    end

    self.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions("PBL", "PBL")
    icon:Register("PBL", GLDataBroker, self.db.profile.minimap)
    StaticPopupDialogs.CONFIRM_LEAVE_IGNORE = {
        text = "%s",
        button1 = L["confirmYesBtn"],
        button2 = L["confirmNoBtn"],
        OnAccept = function() C_PartyInfo.LeaveParty() end,
        whileDead = 1, hideOnEscape = 1, showAlert = 1,
    }

    if #PBL.db.global.banlist > 0 then
        local index, value
        for index, value in ipairs(PBL.db.global.banlist) do
            local name,_,realm,_,classFile,_,category,_,reason = strsplit("$$",value)
            table.insert(PBL.db.global.blackList, createBanItem(name,realm,normalizeClassToken(classFile),category,reason))

        end
        PBL.db.global.banlist = {}
    end
end

-- --------------------------------------------------------------------------
-- Chat Commands
-- --------------------------------------------------------------------------
-- Insert blacklist information into unit tooltips.
-- TODO: Refactor and potentially move to its own Options.lua module.
--       Rename ChatFilter to "ChatPrefix" or something more fitting.
-- --------------------------------------------------------------------------

PBL:RegisterChatCommand("pbl", "SlashPBLCommand")

-- Opens the main PBL frame.
function PBL:SlashPBLCommand(input)
    if not input or input:trim() == "" then
        --InterfaceOptionsFrame_OpenToCategory(self.optionsFrame)
        PBL:showFrame()
    elseif input:trim() =="config" then
        LibStub("AceConfigDialog-3.0"):Open("PBL")
    else
        LibStub("AceConfigCmd-3.0"):HandleCommand("pbl", "PBL", input)
    end
end

-- Toggles the minimap icon.
function PBL:CommandIcon()
    self.db.profile.minimap.hide = not self.db.profile.minimap.hide
    if self.db.profile.minimap.hide then
        icon:Hide("PBL")
    else
        icon:Show("PBL")
    end
end

-- Toggles the chat prefix.
function PBL:CommandChatFilter()
    self.db.profile.chatfilter.disabled = not self.db.profile.chatfilter.disabled
    if self.db.profile.chatfilter.disabled then
        PBL:Print(L["Chat filter disabled"])
    else
        PBL:Print(L["Chat filter enabled"])
    end
end

-- Toggles popup alerts.
function PBL:CommandAlerts()
    self.db.profile.ShowAlert["LeaveAlert"] = not self.db.profile.ShowAlert["LeaveAlert"]
    if self.db.profile.ShowAlert["LeaveAlert"] then
        PBL:Print(L["Alerts disabled"])
    else
        PBL:Print(L["Alerts enabled"])
    end
end

-- --------------------------------------------------------------------------
-- Utils - isbanned
-- --------------------------------------------------------------------------
-- Check if a given name exists in the blacklist.
-- TODO: Potentially move to Utils.lua
--       Rename to be more fitting - isBlacklisted()
-- --------------------------------------------------------------------------

function isBlacklisted (tab, fullname, guid)
    local upperFullname = strupper(fullname)
    local index, value
    for index, value in ipairs(tab) do
        if guid and value.guid and guid ~= "" and value.guid ~= "" and value.guid == guid then
            return true, index
        end
        if value.name.."-"..value.realm == upperFullname then
            return true, index
        end
    end
    return false, 0
end

-- Backward compatibility alias
function isbanned (tab, val)
    return isBlacklisted(tab, val)
end

-- --------------------------------------------------------------------------
-- Utils - getClassIdx
-- --------------------------------------------------------------------------
-- Returns the class index for storage and reference.
-- TODO: Potentially move to Utils.lua
--       Rename to be more fitting - hasValue()
--       Not necessary? Store global list instead or grab class from unitInfo
-- --------------------------------------------------------------------------

function getClassIndex(tab, val)
    local index, value
    for index, value in ipairs(tab) do
        if value == val then
          return index
        end
    end
    return 0
end

-- Backward compatibility alias
function getClassIdx(tab, val)
    return getClassIndex(tab, val)
end

-- --------------------------------------------------------------------------
-- Utils - rmvfromlist
-- --------------------------------------------------------------------------
-- Removes a user from the blacklist.
-- TODO: Potentially move to Utils.lua
--       Rename to be more fitting - removeBlacklistEntry() or unblacklistPlayer()
-- --------------------------------------------------------------------------

function PBL:removeBlacklistEntry(fullname, idx)
    table.remove(PBL.db.global.blackList, idx)
    PBL:Print("|cff008000"..fullname..L[" Removed from blacklist"])
end

-- Backward compatibility alias
function PBL:rmvfromlist(fullname, idx)
    return PBL:removeBlacklistEntry(fullname, idx)
end

-- --------------------------------------------------------------------------
-- Utils - addtolist
-- --------------------------------------------------------------------------
-- Adds a user to the blacklist.
-- TODO: Potentially move to Utils.lua
--       Rename to be more fitting - addBlacklistEntry() or blacklistPlayer()
-- --------------------------------------------------------------------------

function PBL:addBlacklistEntry(name,realm,classFile,category,reason,note,guid)

    local fullname = name.."-"..realm
    local unitobjtoban = createBanItem(name,realm,classFile,category,reason,note,guid)

    local banned, idx = isBlacklisted(PBL.db.global.blackList, fullname, guid)
    if banned then
      -- PBL:removeBlacklistEntry(fullname, idx)
      -- table.insert(PBL.db.global.blackList, unitobjtoban)
      PBL.db.global.blackList[idx] = unitobjtoban
      PBL:Print("|cffff0000"..fullname..L["'s entry has been successfully edited!"])
    else
      table.insert(PBL.db.global.blackList, unitobjtoban)
      PBL:Print("|cffff0000"..fullname..L[" succesfully added to blacklist!"])
    end
end

-- Backward compatibility alias
function PBL:addtolist(name,realm,classFile,category,reason,note,guid)
    return PBL:addBlacklistEntry(name,realm,classFile,category,reason,note,guid)
end

-- --------------------------------------------------------------------------
-- Utils - clearlist
-- --------------------------------------------------------------------------
-- Completely wipes the blacklist.
-- TODO: Potentially move to Utils.lua
--       Rename to be more fitting - wipeBlacklist()
-- --------------------------------------------------------------------------

function PBL:wipeBlacklist()
    PBL.db.global.blackList = {}
end

-- Backward compatibility alias
function PBL:clearlist()
    return PBL:wipeBlacklist()
end

-- --------------------------------------------------------------------------
-- Utils - blacklistFromContext (12.0.5 RENAMED AND OPTIMIZED)
-- --------------------------------------------------------------------------
-- Adds/removes a user from context menus.
-- 12.0.5: Renamed and optimized for better performance and security
-- --------------------------------------------------------------------------

local TestDropdownMenuList = {"PLAYER","RAID_PLAYER","PARTY","FRIEND"}

for _, menuName in pairs(TestDropdownMenuList) do
    Menu.ModifyMenu("MENU_UNIT_"..menuName, function(ownerRegion, rootDescription, contextData)
        local name = contextData.name
        if not name or name == "" then return end
        local server = contextData.surname or ""

        -- Blizzard may already include the realm in contextData.name.
        if server == "" then
            local n, s = name:match("^([^-]+)-(.+)$")
            if n then
                name, server = n, s
            end
        end
        if server == "" then
            server = getNormalizedRealm()
        end

        local fullname = name.."-"..server
        local selfname, selfrealm = UnitName("player"), getNormalizedRealm()
        if fullname == selfname.."-"..selfrealm then return end

        local guid = contextData.unit and UnitGUID(contextData.unit) or ""
        local exist, i = isBlacklisted(PBL.db.global.blackList, fullname, guid)
        local text = exist and "|cff008000Remove from PBL" or "|cffff0000Add to PBL"
        rootDescription:CreateButton(text, function()
            local classToken = (contextData.unit and UnitClassBase(contextData.unit)) or "UNSPECIFIED"
            local note = "Added from unitframe."
            if exist then
                PBL:removeBlacklistEntry(fullname, i)
            else
                PBL:addBlacklistEntry(name, server, classToken, 1, 1, note, guid)
            end
            PBL:refreshWidgetCore()
        end)
    end)
end

-- --------------------------------------------------------------------------
-- DEPRECATED: Unit Tooltips
-- --------------------------------------------------------------------------
-- Insert blacklist information into unit tooltips.
-- --------------------------------------------------------------------------
-- GameTooltip:HookScript("OnTooltipSetUnit", function(self)
--     local name, unit = self:GetUnit()
--     if UnitIsPlayer(unit) and not UnitIsUnit(unit, "player") and not UnitIsUnit(unit, "party") then
--         local name, realm = UnitName(unit)
--         if realm == nil then
--             realm=GetRealmName()
--             realm=realm:gsub(" ","");
--         end
--         fullname = name .. "-" .. realm;

--         local banned, idx = isbanned(PBL.db.global.blackList,fullname)
--         local p = PBL.db.global.blackList[idx]
--         if banned then
--             local banStr = PBL.db.profile.categories[tonumber(p.catIdx)] .. " (" .. PBL.db.profile.reasons[tonumber(p.reaIdx)] .. ")" .. " - " .. p.note
--             self:AddLine("Blacklisted (PBL): |cffFFFFFF" .. banStr .. "|r", 1, 0, 0, true)
--             self:AddLine(" ")
--             -- self:AddLine(PBL.db.global.blackList[idx].note, 1, 0, 0, true)
--         end
--     end
-- end)

-- --------------------------------------------------------------------------
-- Unit Tooltips (12.0.5 COMPATIBLE)
-- --------------------------------------------------------------------------
-- Insert blacklist information into unit tooltips.
-- 12.0.5: Updated to use TooltipUtil.GetDisplayedUnit for better security and compatibility
-- --------------------------------------------------------------------------
local function OnTooltipSetUnit(tooltip, data)

    -- 12.0.5: Use TooltipUtil.GetDisplayedUnit for secure unit retrieval
    local name, unit, guid = TooltipUtil.GetDisplayedUnit(tooltip)

    -- 12.0.5: Enhanced security checks - prevent secret value errors
    if not unit or issecretvalue(unit) then return end
    if not UnitExists(unit) then return end

    -- 12.1.7: Only process player units (exclude self and party/raid members)
    if UnitIsPlayer(unit)
       and not UnitIsUnit(unit, "player")
       and not UnitInParty(unit)
       and not UnitInRaid(unit) then
        -- 12.0.5: Safe UnitName call with secret value protection
        local name, realm = UnitName(unit)
        if not name or issecretvalue(name) then return end

        -- Handle realm name properly
        if not realm or realm == "" then
            realm = GetNormalizedRealmName() or GetRealmName():gsub(" ", "")
        end

        local fullname = name .. "-" .. realm

        local banned, idx = isbanned(PBL.db.global.blackList, fullname, guid)
        if banned then
            local p = PBL.db.global.blackList[idx]
            local category = PBL.db.profile.categories[tonumber(p.catIdx)] or "Unknown"
            local reason = PBL.db.profile.reasons[tonumber(p.reaIdx)] or "Unknown"
            local banStr = category .. " (" .. reason .. ")" .. " - " .. (p.note or "")

            -- 12.0.5: Safe tooltip modification
            tooltip:AddLine("Blacklisted (PBL): |cffFFFFFF" .. banStr .. "|r", 1, 0, 0, true)
            tooltip:AddLine(" ")
        end
    end
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, OnTooltipSetUnit)


-- --------------------------------------------------------------------------
-- Event Handler - Group Join/Leave
-- --------------------------------------------------------------------------
-- Handles checking for blacklist entries when users join a group.
-- TODO: Refactor for optimization.
--       Rename to be more fitting - OnGroupChange() or eh_GroupChange()
-- --------------------------------------------------------------------------

function PBL:gru_eventhandler()
    local latestGroupMembers = GetNumGroupMembers()

    local previousOnParty = {}
    for _, v in ipairs(self.db.profile.ShowAlert["onparty"]) do
        previousOnParty[v] = true
    end

    local newOnParty = {}
    local toAlert = {}

    local prefix = IsInRaid() and "raid" or "party"
    for i = 1, latestGroupMembers do
        local unitToken = prefix..i
        if UnitExists(unitToken) then
            local name, realm = UnitName(unitToken)
            if name then
                if not realm or realm == "" then
                    realm = getNormalizedRealm()
                end
                local fullname = name.."-"..realm
                local unitGUID = UnitGUID(unitToken)
                if isBlacklisted(PBL.db.global.blackList, fullname, unitGUID) then
                    newOnParty[#newOnParty + 1] = fullname
                    if not previousOnParty[fullname] then
                        toAlert[#toAlert + 1] = fullname
                        PBL:Print("|cffff0000"..L["Here is"], fullname, L["who is in your BlackList"])
                    end
                end
            end
        end
    end

    self.db.profile.ShowAlert["onparty"] = newOnParty
    self.db.profile.ShowAlert["count"] = latestGroupMembers

    if self.db.profile.ShowAlert["LeaveAlert"] == false and #toAlert > 0 then
        local text = table.concat(toAlert, "\n") .. "\n"
        text = text .. (#toAlert > 1 and L["confirmMultipleTxt"] or L["confirmSingleTxt"])
        StaticPopup_Show("CONFIRM_LEAVE_IGNORE", text)
    end
end

PBL:RegisterEvent("GROUP_ROSTER_UPDATE", "gru_eventhandler")

-- --------------------------------------------------------------------------
-- Chat Filter
-- --------------------------------------------------------------------------
-- Adds a prefix to messages from blacklisted users.
-- TODO: Potentially move to Modules.lua
--       Rename to be more fitting - chatPrefix()
-- --------------------------------------------------------------------------

local function myChatFilter(self, event, msg, author, ...)
    if PBL.db.profile.chatfilter.disabled then
        return false
    end

    local authorName, authorRealm = author:match("^([^-]+)-(.+)$")
    if not authorName then
        authorName, authorRealm = author, getNormalizedRealm()
    end

    local exist, i = isBlacklisted(PBL.db.global.blackList, authorName.."-"..authorRealm)
    if exist then
        local banObj = PBL.db.global.blackList[i]
        local categorystr = PBL.db.profile.categories[tonumber(banObj.catIdx)]
        local reasonstr = PBL.db.profile.reasons[tonumber(banObj.reaIdx)]
        local category = ""
        if banObj.catIdx ~= 1 then
            category = " w "..tostring(categorystr)
        end
        return false, "|cffff3030[PBL:"..tostring(reasonstr)..category.."]|cffff7f7f "..msg, author, ...
    end
    return false
end

ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_CHANNEL", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SAY", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_YELL", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_WHISPER", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_RAID", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_PARTY", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_GUILD", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT_LEADER", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_PARTY_LEADER", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_RAID_LEADER", myChatFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_RAID_WARNING", myChatFilter)