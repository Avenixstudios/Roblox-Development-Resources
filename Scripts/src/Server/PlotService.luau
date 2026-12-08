--!strict
--[[
	PlotService: gives each player a free plot on join and frees it on leave.

	Taken from one of our games, with the game-specific parts removed. Works for tycoon plots,
	pet pens, farms and bases.

	Map setup: a folder of plot Models. Each has a PlotIndex number attribute (fill order) and,
	optionally, a SpawnPoint part where the owner's character is placed.

		local plots = PlotService.new(workspace.PlayerPlots)
		plots.onAssigned = function(player, plot) ... build their base from saved data ... end
		plots.onFreed = function(player, plot) ... clear the plot for the next owner ... end
		plots:start()

	Ownership is shown through attributes every client can read: OwnerId and OwnerName on the plot,
	Plot (the plot's name) on the player.
]]

local Players = game:GetService("Players")

local PlotService = {}
PlotService.__index = PlotService

export type Service = typeof(setmetatable(
	{} :: {
		folder: Instance,
		byPlayer: { [Player]: Model },
		onAssigned: ((player: Player, plot: Model) -> ())?,
		onFreed: ((player: Player, plot: Model) -> ())?,
		-- Height above the SpawnPoint to place the character at, and the direction it faces.
		spawnHeight: number,
		spawnFacing: Vector3,
	},
	PlotService
))

function PlotService.new(folder: Instance): Service
	return setmetatable({
		folder = folder,
		byPlayer = {},
		onAssigned = nil,
		onFreed = nil,
		spawnHeight = 3.5,
		spawnFacing = Vector3.new(0, 0, -1),
	}, PlotService)
end

local function plotList(folder: Instance): { Model }
	local list = {}
	for _, child in folder:GetChildren() do
		if child:IsA("Model") then
			table.insert(list, child)
		end
	end
	table.sort(list, function(a, b)
		return (a:GetAttribute("PlotIndex") or 0) < (b:GetAttribute("PlotIndex") or 0)
	end)
	return list
end

function PlotService.get(self: Service, player: Player): Model?
	return self.byPlayer[player]
end

-- Gives the player the first free plot (by PlotIndex). Returns nil when the server is full.
function PlotService.assign(self: Service, player: Player): Model?
	local current = self.byPlayer[player]
	if current then
		return current
	end
	for _, plot in plotList(self.folder) do
		if plot:GetAttribute("OwnerId") == nil then
			plot:SetAttribute("OwnerId", player.UserId)
			plot:SetAttribute("OwnerName", player.DisplayName)
			self.byPlayer[player] = plot
			player:SetAttribute("Plot", plot.Name)
			if self.onAssigned then
				self.onAssigned(player, plot)
			end
			return plot
		end
	end
	warn(`[PlotService] no free plot for {player.Name}; add plots or lower MaxPlayers`)
	return nil
end

function PlotService.free(self: Service, player: Player)
	local plot = self.byPlayer[player]
	if not plot then
		return
	end
	self.byPlayer[player] = nil
	plot:SetAttribute("OwnerId", nil)
	plot:SetAttribute("OwnerName", nil)
	if self.onFreed then
		self.onFreed(player, plot)
	end
end

-- Puts the character on its plot's SpawnPoint, facing spawnFacing.
function PlotService.placeCharacter(self: Service, player: Player, character: Model)
	local plot = self.byPlayer[player]
	local spawnPoint = plot and plot:FindFirstChild("SpawnPoint")
	if not spawnPoint or not spawnPoint:IsA("BasePart") then
		return
	end
	local at = spawnPoint.Position + Vector3.new(0, self.spawnHeight, 0)
	character:PivotTo(CFrame.lookAt(at, at + self.spawnFacing))
end

-- Assigns on join, places each spawned character, frees on leave.
function PlotService.start(self: Service)
	local function onPlayer(player: Player)
		self:assign(player)
		player.CharacterAdded:Connect(function(character)
			-- wait one frame so the default spawn has placed the character first
			task.defer(self.placeCharacter, self, player, character)
		end)
		if player.Character then
			self:placeCharacter(player, player.Character)
		end
	end

	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		self:free(player)
	end)
end

return PlotService
