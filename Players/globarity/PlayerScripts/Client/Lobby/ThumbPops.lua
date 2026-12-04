local SheetWarm = require(script.Parent.Parent.Pixel.SheetWarm)
local Sounds = require(script.Parent.Parent.Sounds)

local ThumbPops = {}
ThumbPops.__index = ThumbPops

function ThumbPops.new(lobbyView)
	local object = setmetatable({}, ThumbPops)
	object.lobbyView = lobbyView
	object.avatars = lobbyView.avatars
	object.list = {}
	object.free = {}
	SheetWarm.keep("thumb")
	return object
end

function ThumbPops:viewOf(p: number)
	local view = self.avatars.views[p]

	if view and view.ready and view.drawnX and not (view.parked or self.lobbyView.tower) then
		return view
	end

	return nil
end

function ThumbPops:pop(slot: number)
	local view = self:viewOf(slot)
	local sprites = view and view.character.sprites

	if not sprites then
		return
	end

	if view.isLocal then
		Sounds.play("ComboTier", 0.5, 1.35)
	end

	local fxThumbPop = sprites:get("fx_thumb_pop") or sprites:get("icon_thumbUp")

	if not fxThumbPop then
		return
	end

	for _, item in self.list do
		if item.view == view then
			item.start = os.clock()
			return
		end
	end

	if #self.list >= 6 then
		return
	end

	local piece = table.remove(self.free)

	if not piece then
		local thumbPop = sprites:holder(self.lobbyView.view.layers.Text, 1000010)
		thumbPop.Name = "ThumbPop"
		piece = { holder = thumbPop, slot = sprites.slot(thumbPop, 1) }
	end

	local ox, oy

	if sprites:get("fx_thumb_pop") then
		ox = 0
		oy = 0
	else
		local frame = fxThumbPop.frames[1]
		ox = math.round(fxThumbPop.anchor[1]) - math.floor(frame[3] / 2)
		oy = math.round(fxThumbPop.anchor[2]) - frame[4]
	end

	table.insert(self.list, {
		slot = slot,
		view = view,
		start = os.clock(),
		piece = piece,
		sprites = sprites,
		sprite = fxThumbPop,
		ox = ox,
		oy = oy
	})
end

function ThumbPops:update()
	for i = #self.list, 1, -1 do
		local item = self.list[i]
		local v = os.clock() - item.start
		local view = self:viewOf(item.slot)
		local piece = item.piece
		local sprites = item.sprites

		if v >= 1.5 or view ~= item.view then
			sprites:park(piece.slot)
			table.insert(self.free, piece)
			table.remove(self.list, i)
		else
			local v2 = 12 * (1 - (1 - v / 1.5) ^ 3)
			piece.holder.Position = UDim2.fromScale(
				view.drawnNameX,
				view.drawnName + sprites:snap(14) - sprites:snap(v2)
			)
			local v3 = math.min(#item.sprite.frames, math.floor(v / 0.09) + 1)
			sprites:apply(piece.slot, item.sprite, v3, false, nil, item.ox, item.oy)
			local v4 = 1.5 - v
			local v5 = not (v4 < 0.3) and 0 or math.ceil((1 - v4 / 0.3) * 3) / 4

			if piece.fade ~= v5 then
				piece.fade = v5
				piece.slot.label.ImageTransparency = v5
			end
		end
	end
end

return ThumbPops