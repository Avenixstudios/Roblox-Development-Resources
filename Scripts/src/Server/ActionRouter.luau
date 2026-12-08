--!strict
--[[
	ActionRouter: every player request that changes data goes through ONE RemoteFunction.

	Taken from one of our games, with the game's own handlers removed.
	The router does the parts every game repeats: a per-player rate limit, a lookup by action
	name, "is the player's data ready", and a pcall so one bad handler can't break the remote.
	Handlers do the game rules and must check every argument (the client can send anything).

		local router = ActionRouter.new(ReplicatedStorage.Remotes.Action, {
			getData = PlayerData.get,
			perSecond = 12,
		})
		router:handle("SellPet", function(player, data, petId)
			if type(petId) ~= "string" or not data.pets[petId] then
				return { ok = false, reason = "BAD_PET" }
			end
			...
			return { ok = true }
		end)
		router:start()

	Client: local result = Remotes.Action:InvokeServer("SellPet", petId)
	Replies are tables with ok = true/false and a short reason code the UI can turn into text.
]]

local Players = game:GetService("Players")

export type Result = { ok: boolean, reason: string?, [string]: any }
export type Handler = (player: Player, data: any, ...any) -> Result?

export type Options = {
	-- Returns the player's live data, or nil while loading. Handlers get it as their second argument.
	getData: (player: Player) -> any,
	-- Requests allowed per player per second (default 12).
	perSecond: number?,
}

local ActionRouter = {}
ActionRouter.__index = ActionRouter

export type Router = typeof(setmetatable(
	{} :: {
		remote: RemoteFunction,
		options: Options,
		handlers: { [string]: Handler },
		budget: { [Player]: { n: number, t: number } },
	},
	ActionRouter
))

function ActionRouter.new(remote: RemoteFunction, options: Options): Router
	return setmetatable({
		remote = remote,
		options = options,
		handlers = {},
		budget = {},
	}, ActionRouter)
end

function ActionRouter.handle(self: Router, name: string, handler: Handler)
	assert(self.handlers[name] == nil, `ActionRouter: "{name}" already has a handler`)
	self.handlers[name] = handler
end

function ActionRouter.start(self: Router)
	local limit = self.options.perSecond or 12

	self.remote.OnServerInvoke = function(player: Player, name: unknown, ...: any): Result
		local now = os.clock()
		local previous = self.budget[player]
		if not previous or now - previous.t > 1 then
			self.budget[player] = { n = 0, t = now }
		end
		local window = self.budget[player] :: { n: number, t: number }
		window.n += 1
		if window.n > limit then
			return { ok = false, reason = "SLOW_DOWN" }
		end

		local handler = if type(name) == "string" then self.handlers[name] else nil
		if not handler then
			return { ok = false, reason = "UNKNOWN_ACTION" }
		end

		local data = self.options.getData(player)
		if data == nil then
			return { ok = false, reason = "NOT_READY" }
		end

		local ok, result = pcall(handler, player, data, ...)
		if not ok then
			warn(`[ActionRouter] {name}: {result}`)
			return { ok = false, reason = "ERROR" }
		end
		return result or { ok = true }
	end

	Players.PlayerRemoving:Connect(function(player)
		self.budget[player] = nil
	end)
end

return ActionRouter
