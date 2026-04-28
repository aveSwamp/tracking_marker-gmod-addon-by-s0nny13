TOOL.Category = "player_tracker"
TOOL.Name = "marker_tool"
TOOL.ClientConVar = {
    zoneid = "default_id",
    append = "0"
}

-- function BuildPolygons(compiled_zone)
--     local points = compiled_zone.points
--     local polygons = {}
--     local root_vertex = points[1]
--     for point_index = 2, #points - 1 do
--         local new_polygon = {}
--         new_polygon[1] = Vector(root_vertex.x,root_vertex.y,root_vertex.z)
--         new_polygon[2] = Vector(points[point_index].x,points[point_index].y,points[point_index].z)
--         new_polygon[3] = Vector(points[point_index + 1].x,points[point_index + 1].y,points[point_index + 1].z)
--         polygons[#polygons + 1] = new_polygon
--     end
--     return polygons
-- end

function TOOL:LeftClick(trace)
    if not SERVER then return end
    local zone_id = self:GetClientInfo("zoneid")
    local ent = ents.Create("tracking_marker")
    ent:SetPos(trace.HitPos)
    ent:Spawn()
    ent:SetZoneID(zone_id)
    create_marker(zone_id, trace.HitPos.x, trace.HitPos.y, trace.HitPos.z)
end

function TOOL:RightClick(trace)
    if not SERVER then return end
    local zones = compile_zones()
    local append_flag = self:GetClientNumber("append")
    save_zones(zones, append_flag)
    for _, ent in ipairs(ents.FindByClass("tracking_marker")) do
        ent:Remove()
    end
end

function TOOL.BuildCPanel(panel)
    panel:AddControl("Textbox", {
        Label = "Zone ID",
        Command = "marker_tool_zoneid"
    })
    panel:AddControl("CheckBox", {
        Label = "Append zones to existing json",
        Command = "marker_tool_append"
    })
    panel:AddControl("Button", {
        Label = "Spawn compiled zones",
        Command = "marker_tool_spawn_zones"
    })
end

concommand.Add("marker_tool_spawn_zones", function()
    local zones = util.JSONToTable(file.Read("player_tracker/compiled_zones.json", "DATA"))
    -- print("[DEBUG] zones:", util.TableToJSON(zones))
    for zone_index = 1, #zones do
        local ent = ents.Create("tracking_zone")
        local zmin = Vector(zones[zone_index].zone_min.x, zones[zone_index].zone_min.y, zones[zone_index].zone_min.z)
        local zmax = Vector(zones[zone_index].zone_max.x, zones[zone_index].zone_max.y, zones[zone_index].zone_max.z)
        ent:SetPos((zmin + zmax) * 0.5)
        ent:Spawn()
        ent:SetZoneID(zones[zone_index].zone_id)
        ent.zone_min = zmin
        ent.zone_max = zmax
    end
end)