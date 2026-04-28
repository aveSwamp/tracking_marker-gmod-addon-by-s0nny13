ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "tracking_marker"
ENT.Spawnable = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ZoneID")
end