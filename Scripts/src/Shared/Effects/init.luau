--!strict
--[[
	Effects: plays code-built VFX recipes through VFX Forge's emit module (zilibobi/forge-vfx).

	Client only: VFX Forge plays nothing on the server. The server tells clients what to play
	(a RemoteEvent with the recipe name, a position and an optional colour) and each client
	calls Effects.play for itself.

		local Effects = require(ReplicatedStorage.Shared.Effects)
		Effects.start()
		Effects.play("HatchBurst", egg:GetPivot().Position, { color = Color3.fromRGB(255, 200, 60) })

	Add a recipe: a ModuleScript in Recipes/ returning { name, lifetime, build }, then list it in
	`recipes` below (or call Effects.register at runtime).

	Colour: layers whose RarityTint attribute is true get a white-to-colour gradient. This
	module does it itself because VFX Forge's recolor "multiply" mode rotates hue, which
	turns a white layer into the opposite colour.
]]

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local vfx = require(ReplicatedStorage.Packages.ForgeVFX)

export type Recipe = {
	name: string,
	lifetime: number,
	build: () -> BasePart,
}

export type PlayOptions = {
	color: Color3?, -- tint for RarityTint layers
	seed: number?, -- same seed, same random spread (VFX Forge seeding)
}

local recipes: { [string]: Recipe } = {
	HatchBurst = require(script.Recipes.HatchBurst),
}

local Effects = {}

local templates: { [string]: BasePart } = {}
local container: Folder? = nil

local function tintGradient(color: Color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.3, color),
		ColorSequenceKeypoint.new(1, color),
	})
end

local function templateOf(name: string): (Recipe, BasePart)
	local recipe = recipes[name]
	assert(recipe, `Effects: no recipe named {name}`)

	local template = templates[name]
	if not template then
		template = recipe.build()
		templates[name] = template
	end

	return recipe, template
end

-- Starts VFX Forge and makes the folder played effects live in. Safe to call more than once.
function Effects.start()
	if container then
		return
	end
	assert(RunService:IsClient(), "Effects runs on the client; fire a RemoteEvent from the server instead")

	vfx.init()

	local folder = Instance.new("Folder")
	folder.Name = "ClientEffects"
	folder.Parent = workspace
	container = folder
end

function Effects.has(name: string): boolean
	return recipes[name] ~= nil
end

-- Adds or replaces a recipe at runtime (a game's own effects, without editing this module).
function Effects.register(recipe: Recipe)
	recipes[recipe.name] = recipe
	templates[recipe.name] = nil
end

-- Plays a recipe once at a position and cleans it up after recipe.lifetime seconds.
function Effects.play(name: string, position: Vector3, options: PlayOptions?): BasePart
	Effects.start()

	local recipe, template = templateOf(name)
	local effect = template:Clone()
	effect.CFrame = CFrame.new(position)

	local color = if options then options.color else nil
	if color then
		local gradient = tintGradient(color)
		for _, descendant in effect:GetDescendants() do
			if descendant:IsA("ParticleEmitter") and descendant:GetAttribute("RarityTint") == true then
				descendant.Color = gradient
			end
		end
	end

	effect.Parent = container

	local seed = if options then options.seed else nil
	if seed then
		vfx.emit(effect, { seed = seed })
	else
		vfx.emit(effect)
	end

	Debris:AddItem(effect, recipe.lifetime)
	return effect
end

return Effects
