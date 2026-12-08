--!strict
--[[
	PlayerData: the one module that owns player saves, on ProfileStore (lm-loleris/profilestore).

	ProfileStore handles the session lock, autosave and the final save. This module adds the rules
	every game repeats (LihFolk notes "Session Locking and Profile Libraries" and "Saving Correctly"):
		* Studio play tests use their own store by default, so test grants never reach live saves
		* a failed or locked load kicks with a clear message and never saves default data over real data
		* gameplay reads and writes through get / mutate / canMutate, never the DataStore
		* waitReady lets purchase handlers wait for a profile instead of granting into nothing

	Server only. Start it once from your server entry script:

		local PlayerData = require(ServerScriptService.Server.PlayerData)
		PlayerData.start({
			storeName = "PlayerData_v1",
			template = { cash = 0, pets = {}, settings = { music = true } },
		})
		PlayerData.loaded:Connect(function(player, data)
			-- data is the live save table: a change made here is saved
		end)

		PlayerData.mutate(player, function(data) data.cash += 50 end)

	loaded and released are Signals (sleitnick/signal), not BindableEvents. A BindableEvent copies
	every table it carries, so a handler would get a copy of the save and its changes would be lost.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Signal = require(ReplicatedStorage.Packages.Signal)

export type Data = { [string]: any }

export type Options = {
	storeName: string,
	template: Data,
	-- Which store Studio play tests use: "separate" (storeName .. "_Studio", default), "mock" (in memory,
	-- nothing kept between tests) or "live" (the real store: only for checking a real save, carefully).
	studioStore: ("separate" | "mock" | "live")?,
	-- Profile key for a player. Default "Player_<UserId>".
	keyFor: ((player: Player) -> string)?,
}

type Profile = any -- ProfileStore's Profile<T>; kept loose so the template stays a plain table

local PlayerData = {}

-- Fires (player, data) once a profile is loaded and owned by this server. data is the live table,
-- passed by reference, so handlers may read or change it.
PlayerData.loaded = Signal.new()
-- Fires (player) when a loaded profile is released (player left, or another server took the
-- session). It does not fire for a player who left before their profile finished loading.
PlayerData.released = Signal.new()

local profiles: { [Player]: Profile } = {}
type Status = "loading" | "ready" | "failed"

local status: { [Player]: Status? } = {}
local started = false

local function setStatus(player: Player, value: Status?)
	status[player] = value
end

local function defaultKey(player: Player): string
	return `Player_{player.UserId}`
end

-- Returns the store to use and whether it holds test data only.
local function openStore(options: Options)
	local mode = if RunService:IsStudio() then options.studioStore or "separate" else "live"

	if mode == "mock" then
		return ProfileStore.New(options.storeName, options.template).Mock, true
	elseif mode == "separate" then
		-- Test data only, so a lock left by the previous Play may be taken over (Steal) at once.
		return ProfileStore.New(options.storeName .. "_Studio", options.template), true
	end
	return ProfileStore.New(options.storeName, options.template), false
end

function PlayerData.start(options: Options)
	assert(RunService:IsServer(), "PlayerData runs on the server")
	assert(not started, "PlayerData.start was called twice")
	started = true

	local store, isTestStore = openStore(options)
	local keyFor: (Player) -> string = options.keyFor or defaultKey

	local function onPlayerAdded(player: Player)
		setStatus(player, "loading")

		local profile = store:StartSessionAsync(keyFor(player), {
			Steal = isTestStore,
			Cancel = function()
				return player.Parent ~= Players
			end,
		})

		if profile == nil then
			setStatus(player, "failed")
			if player.Parent == Players then
				player:Kick("Your save could not be loaded right now. Nothing was lost - please rejoin in a minute.")
			end
			return
		end

		profile:AddUserId(player.UserId) -- GDPR: lets the profile be found and erased by user id
		profile:Reconcile() -- fills keys added to the template since this save was made

		profile.OnSessionEnd:Connect(function()
			local wasLoaded = profiles[player] == profile
			profiles[player] = nil
			setStatus(player, nil)
			if wasLoaded then
				PlayerData.released:Fire(player)
			end
			if player.Parent == Players then
				player:Kick("Your save was opened on another server. Please rejoin.")
			end
		end)

		if player.Parent == Players then
			profiles[player] = profile
			setStatus(player, "ready")
			PlayerData.loaded:Fire(player, profile.Data)
		else
			profile:EndSession() -- left while loading
		end
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			profile:EndSession() -- final save + releases the lock; OnSessionEnd clears our tables
		else
			setStatus(player, nil)
		end
	end)
end

-- The live data table, or nil while loading / after release. Read it; change it through mutate.
function PlayerData.get(player: Player): Data?
	local profile = profiles[player]
	if profile and profile:IsActive() then
		return profile.Data
	end
	return nil
end

-- True when changes to this player's data will be saved. Check before granting anything valuable.
function PlayerData.canMutate(player: Player): boolean
	local profile = profiles[player]
	return profile ~= nil and profile:IsActive()
end

-- Runs fn on the data if it can be saved. fn must not yield, so related changes land together.
function PlayerData.mutate(player: Player, fn: (data: Data) -> ()): boolean
	local data = PlayerData.get(player)
	if not data then
		return false
	end
	fn(data)
	return true
end

-- Yields until the profile is "ready" or "failed" (or the player leaves / timeout). Use it in
-- ProcessReceipt before deciding: not ready means return NotProcessedYet, never grant.
function PlayerData.waitReady(player: Player, timeout: number?): ("ready" | "failed")?
	local deadline = os.clock() + (timeout or 30)
	while player.Parent == Players and os.clock() < deadline do
		local s = status[player]
		if s == "ready" or s == "failed" then
			return s
		end
		task.wait(0.1)
	end
	return nil
end

return PlayerData
