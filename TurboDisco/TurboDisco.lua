local ADDON_NAME = ...

-- Labels shown in Options > Keybindings > AddOns (names must match Bindings.xml)
BINDING_HEADER_TURBODISCO = "Turbo Disco"
BINDING_NAME_TURBODISCO_SUMMON = "Summon random mount"

local DEFAULTS = {
	favoritesOnly = false, -- only pick from mounts marked as favorites in the Mount Journal
	preferFlying = true,   -- in flyable areas, pick only flying-capable mounts
	safeDismount = true,   -- don't dismount while in the air
}

-- mountTypeID values from C_MountJournal.GetMountInfoExtraByID.
-- If Blizzard adds new mount types, add them here.
local FLYING_TYPES = {
	[247] = true, -- Red Flying Cloud
	[248] = true, -- standard flying
	[398] = true, -- Kua'fon
	[402] = true, -- skyriding (dragonriding)
	[407] = true, -- flying + aquatic
	[424] = true, -- flying, skyriding-capable
	[436] = true, -- flying + aquatic (Wavewhisker)
	[437] = true, -- flying discs
}

local AQUATIC_TYPES = {
	[231] = true, -- Riding Turtle / Sea Turtle
	[232] = true, -- Vashj'ir Seahorse
	[254] = true, -- underwater mounts
	[407] = true, -- flying + aquatic
	[412] = true, -- ground + aquatic (Ottuks)
	[436] = true, -- flying + aquatic (Wavewhisker)
}

local PREFIX = "|cff33ccffTurbo Disco:|r "
local lastMountID

local function Print(msg)
	print(PREFIX .. msg)
end

local function IsUnderwater()
	if IsSubmerged then
		return IsSubmerged()
	end
	return IsSwimming()
end

local function CanFlyHere()
	if IsAdvancedFlyableArea and IsAdvancedFlyableArea() then
		return true
	end
	return IsFlyableArea()
end

-- Returns a list of mount IDs the player can summon right now.
local function GetUsableMounts()
	local db = TurboDiscoDB
	local usable = {}
	for _, mountID in ipairs(C_MountJournal.GetMountIDs()) do
		local _, _, _, _, isUsable, _, isFavorite, _, _, shouldHideOnChar, isCollected =
			C_MountJournal.GetMountInfoByID(mountID)
		if isCollected and isUsable and not shouldHideOnChar
			and (isFavorite or not db.favoritesOnly) then
			usable[#usable + 1] = mountID
		end
	end
	return usable
end

local function FilterByType(mounts, types)
	local result = {}
	for _, mountID in ipairs(mounts) do
		local _, _, _, _, mountTypeID = C_MountJournal.GetMountInfoExtraByID(mountID)
		if types[mountTypeID] then
			result[#result + 1] = mountID
		end
	end
	return result
end

-- Picks the best pool for the current situation, falling back to anything usable.
local function GetCandidatePool()
	local usable = GetUsableMounts()
	if #usable == 0 then
		return usable
	end

	if IsUnderwater() then
		local aquatic = FilterByType(usable, AQUATIC_TYPES)
		if #aquatic > 0 then
			return aquatic
		end
	end

	if TurboDiscoDB.preferFlying and CanFlyHere() then
		local flying = FilterByType(usable, FLYING_TYPES)
		if #flying > 0 then
			return flying
		end
	end

	return usable
end

local function PickRandom(pool)
	if #pool == 1 then
		return pool[1]
	end
	-- Avoid summoning the same mount twice in a row.
	local mountID
	repeat
		mountID = pool[math.random(#pool)]
	until mountID ~= lastMountID
	return mountID
end

-- Called by the keybinding (Bindings.xml) and the slash command.
function TurboDisco_Summon()
	if IsMounted() then
		if TurboDiscoDB.safeDismount and IsFlying() then
			Print("You're flying — land first (or turn off safe dismount with /td safe).")
			return
		end
		Dismount()
		return
	end

	if InCombatLockdown() or UnitAffectingCombat("player") then
		Print("Can't summon a mount in combat.")
		return
	end

	local pool = GetCandidatePool()
	if #pool == 0 then
		if TurboDiscoDB.favoritesOnly then
			Print("No usable favorite mounts here. Toggle favorites-only with /td fav.")
		else
			Print("No usable mounts here.")
		end
		return
	end

	local mountID = PickRandom(pool)
	lastMountID = mountID
	C_MountJournal.SummonByID(mountID)
end

local function OnOff(value)
	return value and "|cff00ff00on|r" or "|cffff0000off|r"
end

local function PrintStatus()
	local db = TurboDiscoDB
	Print("favorites only: " .. OnOff(db.favoritesOnly)
		.. ", prefer flying: " .. OnOff(db.preferFlying)
		.. ", safe dismount: " .. OnOff(db.safeDismount))
end

local function Toggle(key, label)
	TurboDiscoDB[key] = not TurboDiscoDB[key]
	Print(label .. " " .. OnOff(TurboDiscoDB[key]))
end

SLASH_TURBODISCO1 = "/turbodisco"
SLASH_TURBODISCO2 = "/td"
SlashCmdList.TURBODISCO = function(msg)
	local cmd = strtrim(msg or ""):lower()
	if cmd == "" or cmd == "mount" then
		TurboDisco_Summon()
	elseif cmd == "fav" or cmd == "favorites" then
		Toggle("favoritesOnly", "Favorites only:")
	elseif cmd == "fly" then
		Toggle("preferFlying", "Prefer flying:")
	elseif cmd == "safe" then
		Toggle("safeDismount", "Safe dismount:")
	elseif cmd == "status" then
		PrintStatus()
	else
		Print("commands:")
		print("  /td — summon a random mount (or dismount)")
		print("  /td fav — toggle favorites-only")
		print("  /td fly — toggle preferring flying mounts where you can fly")
		print("  /td safe — toggle refusing to dismount mid-air")
		print("  /td status — show current settings")
		print("  Set the keybind under Options > Keybindings > AddOns > Turbo Disco.")
	end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
	if name ~= ADDON_NAME then
		return
	end
	TurboDiscoDB = TurboDiscoDB or {}
	for key, value in pairs(DEFAULTS) do
		if TurboDiscoDB[key] == nil then
			TurboDiscoDB[key] = value
		end
	end
	self:UnregisterEvent("ADDON_LOADED")
end)
