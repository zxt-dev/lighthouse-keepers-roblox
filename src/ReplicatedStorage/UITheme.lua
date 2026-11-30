-- Shared look for all UI: the drowned lighthouse.
-- Rotted wood, rusted iron, hanging chains, swaying algae, barnacles and candle gold.
-- Make a ModuleScript in ReplicatedStorage named "UITheme" and paste this in.
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local UI = {}
UI.Fast = false
UI._tweens = {}
UI._fogs = {}

local function pickFont(name, fallback)
	local ok, font = pcall(function()
		return Enum.Font[name]
	end)
	if ok and font then
		return font
	end
	return fallback
end

UI.TitleFont = pickFont("GrenzeGotisch", Enum.Font.Antique)
UI.BodyFont = pickFont("Merriweather", Enum.Font.Antique)

UI.Colors = {
	Ink = Color3.fromRGB(12, 15, 17),
	Abyss = Color3.fromRGB(18, 30, 32),
	Wood = Color3.fromRGB(70, 50, 35),
	Iron = Color3.fromRGB(88, 90, 88),
	Rust = Color3.fromRGB(128, 70, 40),
	Gold = Color3.fromRGB(200, 164, 92),
	Bone = Color3.fromRGB(228, 220, 198),
	Algae = Color3.fromRGB(38, 72, 52),
	Blood = Color3.fromRGB(140, 30, 30),
	Teal = Color3.fromRGB(60, 110, 108),
}
local C = UI.Colors

function UI.new(className, props, parent)
	local inst = Instance.new(className)
	for key, value in pairs(props or {}) do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end
local new = UI.new

function UI.tween(inst, seconds, props)
	local t = TweenService:Create(inst, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local tween = UI.tween

local function circle(inst)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, inst)
end

local function sway(inst, amount, seconds)
	local base = inst.Rotation
	inst.Rotation = base - amount
local tw = TweenService:Create(inst, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = base + amount })
	table.insert(UI._tweens, tw)
	if not UI.Fast then
		tw:Play()
	end
end

-- ---------- decorations ----------

-- Strands of algae hanging from the top edge of `parent`
function UI.Algae(parent, count, maxLength, seed)
	local rng = Random.new(seed or 5)
	local holder = new("Frame", { Name = "Algae", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, maxLength + 10), ZIndex = 10 }, parent)
	for i = 1, count do
		local x = (i - 0.5) / count + rng:NextNumber(-0.02, 0.02)
		local length = rng:NextInteger(math.floor(maxLength * 0.3), maxLength)
		local width = rng:NextInteger(3, 6)
		local strand = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(x, 0, 0, -2),
			Size = UDim2.new(0, width, 0, length),
			BackgroundColor3 = C.Algae,
			BorderSizePixel = 0,
			Rotation = rng:NextNumber(-3, 3),
		}, holder)
		circle(strand)
		new("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(150, 170, 150), Color3.fromRGB(255, 255, 255)),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.75) }),
			Rotation = 90,
		}, strand)
		for _ = 1, rng:NextInteger(1, 3) do
			local leaf = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, rng:NextInteger(-5, 5), rng:NextNumber(0.3, 0.9), 0),
				Size = UDim2.new(0, rng:NextInteger(5, 9), 0, rng:NextInteger(9, 16)),
				BackgroundColor3 = C.Algae,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				Rotation = rng:NextInteger(-50, 50),
			}, strand)
			circle(leaf)
		end
		sway(strand, rng:NextNumber(2, 4), rng:NextNumber(2.5, 4.5))
	end
	return holder
end

-- Little grey barnacle clusters along the bottom edge
function UI.Barnacles(parent, count, seed)
	local rng = Random.new(seed or 9)
	local holder = new("Frame", { Name = "Barnacles", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 9 }, parent)
	for _ = 1, count do
		local cx = rng:NextNumber(0.03, 0.97)
		for _ = 1, rng:NextInteger(2, 4) do
			local size = rng:NextInteger(4, 9)
			local b = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(cx, rng:NextInteger(-8, 8), 1, -rng:NextInteger(3, 12)),
				Size = UDim2.new(0, size, 0, size),
				BackgroundColor3 = Color3.fromRGB(150, 156, 150),
				BorderSizePixel = 0,
			}, holder)
			circle(b)
			new("UIStroke", { Color = Color3.fromRGB(30, 34, 34), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
		end
	end
	return holder
end

-- Vertical chain of links hanging from `Position` (use a negative Y to start off-screen)
function UI.Chain(parent, opts)
	local length = opts.Length or 200
	local column = new("Frame", {
		Name = "Chain",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = opts.Position or UDim2.new(0.5, 0, 0, -10),
		Size = UDim2.new(0, 16, 0, length),
		ZIndex = opts.ZIndex or 2,
	}, parent)
	local y, i = 0, 0
	while y < length do
		local wide = i % 2 == 0
		local link = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, y),
			Size = UDim2.new(0, wide and 14 or 6, 0, 24),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, column)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, link)
		new("UIStroke", {
			Color = (i % 3 == 0) and C.Rust or C.Iron,
			Thickness = wide and 3 or 4,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, link)
		y += 17
		i += 1
	end
	sway(column, 1.6, 3.5 + (length % 7) * 0.2)
	return column
end

-- Gold line that fades at both ends, with a diamond in the middle
function UI.Ornament(parent, props)
	local line = new("Frame", {
		Name = "Ornament",
		BackgroundColor3 = C.Gold,
		BorderSizePixel = 0,
		Size = props.Size or UDim2.new(0.8, 0, 0, 1),
		Position = props.Position or UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, parent)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, line)
	new("Frame", {
		Rotation = 45,
		Size = UDim2.new(0, 8, 0, 8),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = C.Gold,
		BorderSizePixel = 0,
	}, line)
	return line
end

-- Dark edges, like looking out of a ship's porthole
function UI.Vignette(parent, edgeTransparency)
	edgeTransparency = edgeTransparency or 0.25
	local holder = new("Frame", { Name = "Vignette", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) }, parent)
	local function strip(size, position, anchor, rotation)
		local f = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = size, Position = position, AnchorPoint = anchor }, holder)
		new("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, edgeTransparency), NumberSequenceKeypoint.new(1, 1) }),
		}, f)
	end
	strip(UDim2.new(1, 0, 0.28, 0), UDim2.new(0, 0, 0, 0), Vector2.new(0, 0), 90)
	strip(UDim2.new(1, 0, 0.28, 0), UDim2.new(0, 0, 1, 0), Vector2.new(0, 1), 270)
	strip(UDim2.new(0.2, 0, 1, 0), UDim2.new(0, 0, 0, 0), Vector2.new(0, 0), 0)
	strip(UDim2.new(0.2, 0, 1, 0), UDim2.new(1, 0, 0, 0), Vector2.new(1, 0), 180)
	return holder
end

-- Slow drifting sea fog
function UI.Fog(parent, count)
	local holder = new("Frame", { Name = "Fog", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true, Visible = not UI.Fast }, parent)
	table.insert(UI._fogs, holder)
	for i = 1, count or 3 do
		local y = 0.12 + 0.28 * (i - 1)
		local band = new("Frame", {
			BackgroundColor3 = Color3.fromRGB(150, 172, 170),
			BorderSizePixel = 0,
			Size = UDim2.new(1.4, 0, 0.2, 0),
			Position = UDim2.new(-0.4, 0, y, 0),
		}, holder)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 0.93),
				NumberSequenceKeypoint.new(0.7, 0.93),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, band)
local tw = TweenService:Create(band, TweenInfo.new(28 + i * 9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.new(0, 0, y, 0) })
		table.insert(UI._tweens, tw)
		if not UI.Fast then
			tw:Play()
		end
	end
	return holder
end

-- ---------- 3D anchor (used in the main menu and as a prop in the port) ----------
function UI.BuildAnchorModel()
	local model = Instance.new("Model")
	model.Name = "Anchor"
	local rust = Color3.fromRGB(96, 66, 46)

	local function part(size, cframe, shape, color)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Material = Enum.Material.Metal
		p.Color = color or Color3.fromRGB(74, 72, 68)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Size = size
		p.CFrame = cframe
		p.Parent = model
		return p
	end

	local CYL = Enum.PartType.Cylinder
	local shank = part(Vector3.new(10, 0.8, 0.8), CFrame.Angles(0, 0, math.rad(90)), CYL)
	model.PrimaryPart = shank
	part(Vector3.new(5, 0.6, 0.6), CFrame.new(0, 3.6, 0), CYL, rust)

	for i = 0, 11 do
		local a = (i / 12) * math.pi * 2
		part(Vector3.new(0.65, 0.22, 0.22), CFrame.new(math.cos(a) * 0.95, 5.9 + math.sin(a) * 0.95, 0) * CFrame.Angles(0, 0, a + math.pi / 2), CYL)
	end

	local cy, r = -2.2, 2.8
	local from, to, steps = math.rad(195), math.rad(345), 14
	local step = (to - from) / steps
	for k = 0, steps - 1 do
		local m = from + (k + 0.5) * step
		local color = (k % 3 == 0) and rust or nil
		part(Vector3.new(r * step * 1.08, 0.75, 0.75), CFrame.new(r * math.cos(m), cy + r * math.sin(m), 0) * CFrame.Angles(0, 0, m + math.pi / 2), CYL, color)
	end

	for _, s in ipairs({ -1, 1 }) do
		part(Vector3.new(1.5, 0.6, 0.5), CFrame.new(s * 2.85, -2.55, 0) * CFrame.Angles(0, 0, s * math.rad(-40)), nil, rust)
	end
	return model
end

function UI.Anchor3D(parent, props)
	local vp = new("ViewportFrame", {
		Name = "Anchor3D",
		BackgroundTransparency = 1,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		Ambient = Color3.fromRGB(110, 118, 120),
		LightColor = Color3.fromRGB(255, 214, 160),
		LightDirection = Vector3.new(-1, -1, -0.6),
	}, parent)
	local model = UI.BuildAnchorModel()
	model.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = 38
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 0, 24), Vector3.new(0, 0, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam

	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not vp.Parent then
			conn:Disconnect()
			return
		end
		if UI.Fast then
			return
		end
		local t = os.clock() - t0
		model:PivotTo(CFrame.Angles(0, t * 0.5, 0) * CFrame.Angles(0, 0, math.sin(t * 0.8) * 0.06))
	end)
	return vp
end

-- ---------- panels, buttons, bars ----------

-- Rotted-plank panel with double border, rivets, hanging algae and barnacles.
-- Returns: root, content (put your things in here), titleLabel
function UI.Panel(parent, opts)
	opts = opts or {}
	local root = new("Frame", {
		Name = opts.Name or "Panel",
		Size = opts.Size or UDim2.new(0, 420, 0, 300),
		Position = opts.Position or UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = opts.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.Wood,
		BorderSizePixel = 0,
		ZIndex = opts.ZIndex or 1,
		Visible = opts.Visible ~= false,
		LayoutOrder = opts.LayoutOrder or 0,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, root)
	new("UIStroke", { Color = Color3.fromRGB(120, 96, 56), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, root)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(85, 80, 76)), Rotation = 90 }, root)

	-- plank seams
	local planks = new("Frame", { Name = "Planks", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true }, root)
	local rng = Random.new(3)
	local rows = 7
	for i = 0, rows - 1 do
		if i > 0 then
			new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, i / rows, 0), BackgroundColor3 = Color3.fromRGB(10, 7, 5), BackgroundTransparency = 0.3, BorderSizePixel = 0 }, planks)
			new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, i / rows, 1), BackgroundColor3 = Color3.fromRGB(110, 86, 60), BackgroundTransparency = 0.8, BorderSizePixel = 0 }, planks)
		end
		new("Frame", { Size = UDim2.new(0, 1, 1 / rows, 0), Position = UDim2.new(rng:NextNumber(0.1, 0.9), 0, i / rows, 0), BackgroundColor3 = Color3.fromRGB(10, 7, 5), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, planks)
	end

	-- double border
	local inner = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 7, 0, 7), Size = UDim2.new(1, -14, 1, -14) }, root)
	new("UICorner", { CornerRadius = UDim.new(0, 5) }, inner)
	new("UIStroke", { Color = Color3.fromRGB(26, 18, 12), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inner)
	local hairline = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 11, 0, 11), Size = UDim2.new(1, -22, 1, -22) }, root)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, hairline)
	new("UIStroke", { Color = C.Gold, Thickness = 1, Transparency = 0.65, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hairline)

	-- rivets
	for _, corner in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
		local rivet = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(corner[1], corner[1] == 0 and 15 or -15, corner[2], corner[2] == 0 and 15 or -15),
			Size = UDim2.new(0, 7, 0, 7),
			BackgroundColor3 = C.Iron,
			BorderSizePixel = 0,
		}, root)
		circle(rivet)
		new("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rivet)
	end

	local titleLabel
	local titleHeight = 14
	if opts.Title ~= nil then
		titleHeight = opts.TitleHeight or 52
		titleLabel = new("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 24, 0, 8),
			Size = UDim2.new(1, -48, 0, titleHeight - 18),
			Text = opts.Title,
			Font = UI.TitleFont,
			TextColor3 = C.Gold,
			TextScaled = true,
		}, root)
		new("UITextSizeConstraint", { MaxTextSize = opts.TitleSize or 30, MinTextSize = 8 }, titleLabel)
		new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5 }, titleLabel)
		UI.Ornament(root, { Position = UDim2.new(0.5, 0, 0, titleHeight - 4), Size = UDim2.new(0.8, 0, 0, 1) })
	end

	local content = new("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, titleHeight + 4),
		Size = UDim2.new(1, -36, 1, -(titleHeight + 22)),
	}, root)

	if opts.Barnacles ~= 0 then
		UI.Barnacles(root, opts.Barnacles or 6, 11)
	end
	if opts.Algae ~= 0 then
		UI.Algae(root, opts.Algae or 10, opts.AlgaeLength or 36, 7)
	end
	return root, content, titleLabel
end

-- Buttons. Style: "Ghost" (text with candle-lit flourishes on hover), "Primary" (framed), "Danger" (framed, blood red)
function UI.Button(parent, text, opts)
	opts = opts or {}
	local style = opts.Style or "Ghost"
	local accent = (style == "Danger") and Color3.fromRGB(190, 60, 55) or C.Gold
	local textColor = (style == "Danger") and Color3.fromRGB(222, 140, 130) or C.Bone

	local btn = new("TextButton", {
		Name = opts.Name or text,
		Text = text,
		Size = opts.Size or UDim2.new(0, 240, 0, 44),
		Position = opts.Position or UDim2.new(0, 0, 0, 0),
		AnchorPoint = opts.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = opts.LayoutOrder or 0,
		BackgroundColor3 = Color3.fromRGB(18, 28, 30),
		BackgroundTransparency = (style == "Ghost") and 1 or 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = UI.TitleFont,
		TextColor3 = textColor,
		TextScaled = true,
	}, parent)
	new("UITextSizeConstraint", { MaxTextSize = opts.MaxTextSize or 26, MinTextSize = 8 }, btn)
	new("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, btn)

	local stroke, lineL, lineR, diaL, diaR
	if style ~= "Ghost" then
		new("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
		stroke = new("UIStroke", { Color = accent, Thickness = 1.5, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	else
		local function line(left)
			local f = new("Frame", {
				BackgroundColor3 = accent,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 0, 1),
				AnchorPoint = Vector2.new(left and 0 or 1, 0.5),
				Position = UDim2.new(left and 0 or 1, 0, 0.5, 0),
			}, btn)
			new("UIGradient", {
				Transparency = NumberSequence.new(left and { NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) } or { NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
			}, f)
			return f
		end
		local function diamond(left)
			return new("Frame", {
				Rotation = 45,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(left and 0.16 or 0.84, 0, 0.5, 0),
				Size = UDim2.new(0, 0, 0, 0),
				BackgroundColor3 = accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, btn)
		end
		lineL, lineR, diaL, diaR = line(true), line(false), diamond(true), diamond(false)
	end

	local function setHover(on)
		tween(btn, 0.15, { TextColor3 = on and accent or textColor })
		if stroke then
			tween(stroke, 0.15, { Transparency = on and 0 or 0.25 })
		end
		if lineL then
			tween(lineL, 0.2, { Size = UDim2.new(on and 0.13 or 0, 0, 0, 1) })
			tween(lineR, 0.2, { Size = UDim2.new(on and 0.13 or 0, 0, 0, 1) })
			for _, d in ipairs({ diaL, diaR }) do
				tween(d, 0.2, { Size = on and UDim2.new(0, 7, 0, 7) or UDim2.new(0, 0, 0, 0), BackgroundTransparency = on and 0 or 1 })
			end
		end
	end
	btn.MouseEnter:Connect(function()
		setHover(true)
	end)
	btn.MouseLeave:Connect(function()
		setHover(false)
	end)
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			setHover(true)
		end
	end)
	btn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			task.delay(0.15, function()
				setHover(false)
			end)
		end
	end)
	return btn
end

-- Round iron button (attack, dodge, +/-)
function UI.RoundButton(parent, text, opts)
	opts = opts or {}
	local btn = new("TextButton", {
		Name = opts.Name or text,
		Text = text,
		Size = opts.Size or UDim2.new(0, 84, 0, 84),
		Position = opts.Position or UDim2.new(0, 0, 0, 0),
		AnchorPoint = opts.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = opts.LayoutOrder or 0,
		BackgroundColor3 = Color3.fromRGB(26, 24, 22),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = UI.TitleFont,
		TextColor3 = C.Bone,
		TextScaled = true,
	}, parent)
	circle(btn)
	new("UITextSizeConstraint", { MaxTextSize = opts.MaxTextSize or 24, MinTextSize = 8 }, btn)
	new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, btn)
	local stroke = new("UIStroke", { Color = Color3.fromRGB(112, 104, 92), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	local ring = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -8, 1, -8) }, btn)
	circle(ring)
	new("UIStroke", { Color = C.Gold, Thickness = 1, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
	btn.MouseButton1Down:Connect(function()
		tween(stroke, 0.08, { Color = C.Gold })
		tween(btn, 0.08, { TextColor3 = C.Gold })
	end)
	local function release()
		tween(stroke, 0.2, { Color = Color3.fromRGB(112, 104, 92) })
		tween(btn, 0.2, { TextColor3 = C.Bone })
	end
	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)
	return btn
end

-- Slim status bar with a gold frame (health, stamina, lighthouse)
function UI.Bar(parent, opts)
	local frame = new("Frame", {
		Name = opts.Name or "Bar",
		Size = opts.Size,
		Position = opts.Position or UDim2.new(0, 0, 0, 0),
		AnchorPoint = opts.AnchorPoint or Vector2.new(0, 0),
		BackgroundColor3 = Color3.fromRGB(8, 8, 9),
		BorderSizePixel = 0,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 3) }, frame)
	new("UIStroke", { Color = Color3.fromRGB(150, 128, 86), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
	local track = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4), ClipsDescendants = true }, frame)
	local fill = new("Frame", { BackgroundColor3 = opts.Color or C.Gold, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0) }, track)
	new("UICorner", { CornerRadius = UDim.new(0, 2) }, fill)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 120, 120)), Rotation = 90 }, fill)

	if opts.Label then
		local label = new("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Text = opts.Label,
			Font = UI.TitleFont,
			TextColor3 = C.Bone,
			TextScaled = true,
			ZIndex = 3,
		}, frame)
		new("UITextSizeConstraint", { MaxTextSize = 13 }, label)
		new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }, label)
	end

	local bar = { Frame = frame, Fill = fill }
	function bar.Set(ratio, color)
		ratio = math.clamp(ratio, 0, 1)
		tween(fill, 0.25, { Size = UDim2.new(ratio, 0, 1, 0) })
		if color then
			fill.BackgroundColor3 = color
		end
	end
	return bar
end

-- pause or resume every looping UI animation (algae, chains, fog) and the spinning anchor
function UI.SetFast(on)
	UI.Fast = on
	for _, tw in ipairs(UI._tweens) do
		pcall(function()
			if on then
				tw:Pause()
			else
				tw:Play()
			end
		end)
	end
	for _, f in ipairs(UI._fogs) do
		if f.Parent then
			f.Visible = not on
		end
	end
end

return UI
