include("shared.lua")

function ENT:Draw()
    render.SetMaterial(Material("sprites/light_glow02_add"))
    render.DrawSprite(self:GetPos(), 64, 64, Color(0, 255, 0, 255))
end