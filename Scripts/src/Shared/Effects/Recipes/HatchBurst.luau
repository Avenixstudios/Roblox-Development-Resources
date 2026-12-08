--!strict
--[[
	HatchBurst: the burst that plays when an egg opens.

	Built only from Studio's own particle textures (rbxasset://textures/particles/...), so it
	needs no uploads and works in any place.

	Layers (all one burst, no looping):
		Flash      soft glow at the centre, grows and fades          (takes the rarity colour)
		Ring       flat shockwave on the ground, 2 studs below       (takes the rarity colour)
		Sparkles   bright stars thrown out in every direction        (takes the rarity colour)
		Confetti*  four colours of paper squares that flutter down   (keeps its own colours)

	VFX Forge reads the timing from attributes on each emitter:
		EmitCount     particles per emit
		EmitDelay     seconds after emit() before this layer fires
		EmitDuration  0 = a single burst
	RarityTint = true marks the layers that Effects.play recolours.

	Origin: the part's position is the egg's centre. Play it upright (Effects.play only uses the
	position), so the ring lies flat.
]]

local TEXTURES = "rbxasset://textures/particles/"

local Recipe = {}

Recipe.name = "HatchBurst"
-- Longest EmitDelay + longest Lifetime, rounded up: how long a played copy is kept before cleanup.
Recipe.lifetime = 2.5

local function kp(time: number, value: number): NumberSequenceKeypoint
	return NumberSequenceKeypoint.new(time, value)
end

local function newEmitter(parent: Instance, name: string, count: number, delay: number, tint: boolean): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Enabled = false
	emitter.LockedToPart = false
	emitter:SetAttribute("EmitCount", count)
	emitter:SetAttribute("EmitDelay", delay)
	emitter:SetAttribute("EmitDuration", 0)
	emitter:SetAttribute("RarityTint", tint)
	emitter.Parent = parent
	return emitter
end

local CONFETTI_COLOURS: { { name: string, colour: Color3 } } = {
	{ name = "Pink", colour = Color3.fromRGB(255, 92, 170) },
	{ name = "Yellow", colour = Color3.fromRGB(255, 214, 64) },
	{ name = "Cyan", colour = Color3.fromRGB(70, 210, 255) },
	{ name = "Lime", colour = Color3.fromRGB(130, 235, 90) },
}

function Recipe.build(): BasePart
	local root = Instance.new("Part")
	root.Name = Recipe.name
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.Transparency = 1
	root.Size = Vector3.one

	local center = Instance.new("Attachment")
	center.Name = "Center"
	center.Parent = root

	local ground = Instance.new("Attachment")
	ground.Name = "Ground"
	ground.Position = Vector3.new(0, -2, 0)
	ground.Parent = root

	-- Flash: one big soft glow that swells and fades in a third of a second.
	local flash = newEmitter(center, "Flash", 1, 0, true)
	flash.Texture = TEXTURES .. "forcefield_glow_main.dds"
	flash.LightEmission = 1
	flash.Brightness = 3
	flash.Lifetime = NumberRange.new(0.35)
	flash.Speed = NumberRange.new(0)
	flash.Size = NumberSequence.new({ kp(0, 2), kp(1, 9) })
	flash.Transparency = NumberSequence.new({ kp(0, 0.1), kp(1, 1) })
	flash.ZOffset = 1

	-- Ring: a shockwave lying flat on the ground (VelocityPerpendicular + a tiny upward speed).
	local ring = newEmitter(ground, "Ring", 1, 0.04, true)
	ring.Texture = TEXTURES .. "explosion01_shockwave_main.dds"
	ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	ring.EmissionDirection = Enum.NormalId.Top
	ring.Speed = NumberRange.new(0.01)
	ring.SpreadAngle = Vector2.zero
	ring.LightEmission = 1
	ring.Brightness = 2
	ring.Lifetime = NumberRange.new(0.55)
	ring.Size = NumberSequence.new({ kp(0, 1), kp(1, 12) })
	ring.Transparency = NumberSequence.new({ kp(0, 0.15), kp(0.7, 0.6), kp(1, 1) })

	-- Sparkles: stars thrown out fast, braked by drag, shrinking to nothing.
	local sparkles = newEmitter(center, "Sparkles", 28, 0.02, true)
	sparkles.Texture = TEXTURES .. "sparkles_main.dds"
	sparkles.LightEmission = 1
	sparkles.Brightness = 2
	sparkles.Lifetime = NumberRange.new(0.6, 1.1)
	sparkles.Speed = NumberRange.new(14, 24)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Drag = 5
	sparkles.Acceleration = Vector3.new(0, -6, 0)
	sparkles.Size = NumberSequence.new({ kp(0, 0.9), kp(1, 0) })
	sparkles.Rotation = NumberRange.new(0, 360)
	sparkles.RotSpeed = NumberRange.new(-180, 180)

	-- Confetti: one emitter per colour (a ColorSequence changes colour over a particle's life,
	-- it does not pick one per particle). Squash makes the squares flutter as they fall.
	for _, entry in CONFETTI_COLOURS do
		local confetti = newEmitter(center, "Confetti" .. entry.name, 9, 0.05, false)
		confetti.Texture = TEXTURES .. "SquareParticle.png"
		confetti.Color = ColorSequence.new(entry.colour)
		confetti.LightInfluence = 0.2
		confetti.Lifetime = NumberRange.new(1.2, 1.8)
		confetti.Speed = NumberRange.new(16, 26)
		confetti.EmissionDirection = Enum.NormalId.Top
		confetti.SpreadAngle = Vector2.new(55, 55)
		confetti.Acceleration = Vector3.new(0, -28, 0)
		confetti.Drag = 1.5
		confetti.Size = NumberSequence.new(0.3)
		confetti.Squash = NumberSequence.new({ kp(0, 0), kp(0.25, 1), kp(0.5, -0.5), kp(0.75, 1), kp(1, 0) })
		confetti.Rotation = NumberRange.new(0, 360)
		confetti.RotSpeed = NumberRange.new(-400, 400)
		confetti.Transparency = NumberSequence.new({ kp(0, 0), kp(0.8, 0), kp(1, 1) })
	end

	return root
end

return Recipe
