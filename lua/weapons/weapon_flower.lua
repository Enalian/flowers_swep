SWEP.PrintName = "Цветок"
SWEP.Author = "Enalian"
SWEP.Category = "Flowers"
SWEP.Instructions = "ЛКМ - Подарить цветок\nПКМ - Изменить тип цветка\nR - Изменить цвет цветка"

SWEP.Slot = 3
SWEP.SlotPos = 0

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.HoldType = "pistol"
SWEP.SetupModel = {
	model = "models/3roses/rose6.mdl",
	skin = 0,
	bodygroups = {},

	View = {
		Pos = Vector(20, -7, -6.5),
		Ang = Angle(60, 5, 0),
		Size = Vector(0.5, 0.5, 0.5)
	},
	World = {
		Pos = Vector(3.5, -1, -2),
		Ang = Angle(270, 0, 0)
	}
}
SWEP.Flowers = {
	types = {
		["6"] = "Закрытая роза",
		["7"] = "Расцветающая роза",
		["8"] = "Цветущая роза"
	},

	maxskin = 7,
	[0] = "Красная",
	[1] = "Черная",
	[2] = "Синяя",
	[3] = "Темно-красная",
	[4] = "Оранжевая",
	[5] = "Розовая",
	[6] = "Фиолетовая",
	[7] = "Белая"
}

SWEP.ViewModelFOV = 54
SWEP.ViewModel = Model("models/weapons/c_arms.mdl")
SWEP.WorldModel = Model("models/error.mdl")

SWEP.UseHands = false
SWEP.DrawAmmo = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP.CalcCdTime( tt )
	if tt < 1 then return 0, 0 end
	local min = math.floor(tt / 60)
	local sec = tt - min * 60
	return math.abs(min), math.max(0, math.abs(sec))
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:DrawShadow(false)
end

function SWEP:SetupDataTables()
	self:NetworkVar("Int", "FType")
	self:NetworkVar("Int", "FColor")

	if SERVER then
		self:SetFType(1)
		self:SetFColor(0)
	end
end

function SWEP:PrimaryAttack()
	if CLIENT then return end
	local ply = self:GetOwner()
	local tr = ply:GetEyeTrace()
	if tr.Hit and IsValid(tr.Entity) and tr.Entity:IsPlayer() then
		if self:GetNW2Int("GiftCooldown", CurTime()) > CurTime() then
			local min, sec = self.CalcCdTime(CurTime() - self:GetNW2Int("GiftCooldown", CurTime()))
			return ply:ChatPrint(string.format("[EFlowers]: Вы пока что не можете подарить этот цветок! Попробуйте через %02i:%02i.", min, sec))
		end

		local tar = tr.Entity
		if tar:HasWeapon(self:GetClass()) then return ply:ChatPrint("[EFlowers]: Вы не можете подарть цветок этому игроку, т.к. у него он уже есть.") end

		local tar_tr = tar:GetEyeTrace()
		if tar_tr.Hit and IsValid(tar_tr.Entity) and tar_tr.Entity == ply or not EFlowers.CVars.NeedView:GetBool() then
			tar:Give(self:GetClass())
			local weap = tar:GetWeapon(self:GetClass())
			if weap then
				local cd = EFlowers.CVars.GiftCooldown:GetInt()
				tar:SelectWeapon(self:GetClass())
				weap:SetFColor(self:GetFColor())
				weap:SetFType(self:GetFType())
				weap:SetNW2Int("GiftCooldown", CurTime() + cd)

				local min, sec = self.CalcCdTime(cd)
				ply:ChatPrint(string.format("[EFlowers]: Вы подарили этот прекрасный цветок игроку %s.", tar:Nick()))
				tar:ChatPrint(string.format("[EFlowers]: Вам подарил этот прекрасный цветок игрок %s.", ply:Nick()))
				tar:ChatPrint(string.format("[EFlowers]: Вы сможете передарить его только через %02i:%02i.", min, sec))

				if ulx then
					local msg = string.format("%s<%s> подарил игроку %s<%s> цветок (%s - %s)", ply:Nick(), ply:SteamID(), tar:Nick(), tar:SteamID(), self.Flowers.types[table.GetKeys(self.Flowers.types)[self:GetFType()] or 1] or "rose" .. self:GetFType(), self.Flowers[self:GetFColor()] or self:GetFColor())
					print("[EFlowers] " .. msg)
					ulx.logString(msg)
				end

				ply:StripWeapon(self:GetClass())
			end
		else
			ply:ChatPrint("[EFlowers]: Вы не можете подарить этот цветок этому игроку, т.к. он не смотрит на вас.")
		end
	end
end

function SWEP:SecondaryAttack()
	if CLIENT then return end

	local flowers = self:GetFType() + 1
	if flowers > #table.GetKeys(self.Flowers.types) then flowers = 1 end
	self:SetFType(flowers)
	self:GetOwner():ChatPrint(string.format("[EFlowers]: Тип вашего цветка изменен: %s", self.Flowers.types[table.GetKeys(self.Flowers.types)[self:GetFType()] or 1] or self:GetFType()))

	self:SetNextSecondaryFire(CurTime() + 0.5)
end

function SWEP:Reload()
	if CLIENT then return end

	local timerName = self:GetClass() .. "_" .. self:GetOwner():EntIndex() .. "_reload_delay"
	if timer.Exists(timerName) then return timer.Create(timerName, 0.2, 1, function() end) end

	local flowers = self:GetFColor() + 1
	if flowers > self.Flowers.maxskin then flowers = 0 end
	self:SetFColor(flowers)
	self:GetOwner():ChatPrint(string.format("[EFlowers]: Цвет вашего цветка изменен: %s", self.Flowers[flowers] or flowers))

	timer.Create(timerName, 0.2, 1, function() end)
end

function SWEP:OnDrop()
	SafeRemoveEntity(self)
end

function SWEP:SetupDiskModel()
	if IsValid(self.VWModel) then return end

	self.VWModel = ClientsideModel(self.SetupModel.model)
	self.VWModel:SetSkin(self.SetupModel.skin or 0)
	for k, v in pairs(self.SetupModel.bodygroups or {}) do
		if self.VWModel:GetBodygroup(k) ~= v then self.VWModel:SetBodygroup(k, v) end
	end
end

function SWEP:OnRemove()
	if CLIENT and IsValid(self.VWModel) then SafeRemoveEntity(self.VWModel) end
end

function SWEP:Deploy()
	self:SetFColor(0)
	self:SetFType(1)
	return true
end

function SWEP:Holster()
	self:OnRemove()
	return true
end

function SWEP:ViewModelDrawn( vm )
	self:SetupDiskModel()
	self.VWModel:SetNoDraw(true)
	self.VWModel:SetModel(string.format("models/3roses/rose%i.mdl", table.GetKeys(self.Flowers.types)[self:GetFType()] or "models/3roses/rose6.mdl"))
	self.VWModel:SetSkin(self:GetFColor())

	if isvector(self.SetupModel.View.Size) then
		self.VWModel:DisableMatrix("RenderMultiply")

		local matrix = Matrix()
		matrix:Scale(self.SetupModel.View.Size)
		self.VWModel:EnableMatrix("RenderMultiply", matrix)
	else
		self.VWModel:DisableMatrix("RenderMultiply")
	end

	if IsColor(self.SetupModel.View.Color) then
		self.VWModel:SetColor(self.SetupModel.View.Color)
	else
		self.VWModel:SetColor(Color(255, 255, 255))
	end

	local p, a = LocalToWorld(self.SetupModel.View.Pos, self.SetupModel.View.Ang, vm:GetPos(), vm:GetAngles())
	self.VWModel:SetPos(p)
	self.VWModel:SetAngles(a)
	self.VWModel:SetupBones()
	self.VWModel:DrawModel()
end

function SWEP:DrawWorldModel()
	self:SetupDiskModel()
	self.VWModel:SetNoDraw(true)
	self.VWModel:SetModel(string.format("models/3roses/rose%i.mdl", table.GetKeys(self.Flowers.types)[self:GetFType()] or "models/3roses/rose6.mdl"))
	self.VWModel:SetSkin(self:GetFColor())

	if isvector(self.SetupModel.World.Size) then
		self.VWModel:DisableMatrix("RenderMultiply")

		local matrix = Matrix()
		matrix:Scale(self.SetupModel.World.Size)
		self.VWModel:EnableMatrix("RenderMultiply", matrix)
	else
		self.VWModel:DisableMatrix("RenderMultiply")
	end

	if IsColor(self.SetupModel.World.Color) then
		self.VWModel:SetColor(self.SetupModel.World.Color)
	else
		self.VWModel:SetColor(Color(255, 255, 255))
	end

	if not IsValid(self:GetOwner()) then return end
	local m = self:GetOwner():GetBoneMatrix(self:GetOwner():LookupBone("ValveBiped.Bip01_R_Hand") or 0)
	if not m then return end

	local p, a = LocalToWorld(self.SetupModel.World.Pos, self.SetupModel.World.Ang, m:GetTranslation(), m:GetAngles())
	self.VWModel:SetPos(p)
	self.VWModel:SetAngles(a)
	self.VWModel:SetupBones()
	self.VWModel:SetNoDraw(false)
end