-- definition of tracking marker entity
-- create_marker - creates marker and saves into marker_storage table
-- delete_marker - deletes marker and fixes defragmentation inside marker_storage table
-- defragment_marker_storage - shifts markers inside marker_storage to fillup nil fields
-- delete_copies - deletes copies of markers in the end of marker_storage
-- update_markers - updates markers id inside marker_storage after defragmentation sequence
-- get_all_zones_from_markers - exports table of unique zone_ids from marker_storage
-- get_markers_by_zone - exports table of markers with the same zone_id
-- compile_zones - exports table of compiled zones
-- save_zones - exports compiled_zones table to json file inside addon folder

print("[tracking_marker]: addon started")

local marker_storage = {}

function debug_markers()
    for i = 1, #marker_storage do
        print("marker: " .. marker_storage[i].marker_id .. " zone: " .. marker_storage[i].zone_id)
    end
end

function create_marker(zone_id, x, y, z)
    local new_marker = {}
    new_marker.zone_id = zone_id
    new_marker.marker_id = "mid_" .. (#marker_storage + 1)
    new_marker.pos = {}
    new_marker.pos.x = x
    new_marker.pos.y = y
    new_marker.pos.z = z
    marker_storage[#marker_storage + 1] = new_marker
end

function defragment_marker_storage()
    local shift = 0
    for marker_index = 1, #marker_storage do
        if marker_storage[marker_index] == nil then
            while marker_storage[marker_index] == nil do
                shift = shift + 1
                marker_storage[marker_index] = marker_storage[marker_index + shift]
            end
        end
    end
end

function is_in(val, cont)
    local flag = false
    for i = 1, #cont do
        if val == cont[i] then
            flag = true 
            break 
        end
    end
    return flag
end

function delete_copies()
    local saved_markers = {}
    for marker_index = 1, #marker_storage do
        if is_in(marker_storage[marker_index].marker_id, saved_markers) == false then
            saved_markers[#saved_markers + 1] = marker_storage[marker_index].marker_id
        else
            marker_storage[marker_index] = nil
        end
    end
end

function update_markers()
    for marker_index = 1, #marker_storage do
        marker_storage[marker_index].marker_id = "mid_" .. marker_index
    end
end

function delete_marker(marker_id)
    for marker_index = 1, #marker_storage do
        if marker_id == marker_storage[marker_index].marker_id then
            marker_storage[marker_index] = nil
            break
        end
    end
    defragment_marker_storage()
    delete_copies()
    update_markers()
end

function get_all_zones_from_storage()
    local zone_id_storage = {}
    for marker_index = 1, #marker_storage do
        if not is_in(marker_storage[marker_index].zone_id, zone_id_storage) then
            zone_id_storage[#zone_id_storage + 1] = marker_storage[marker_index].zone_id
        end
    end
    return zone_id_storage
end

function get_markers_by_zone(zone_id, count)
    local markers_by_zone = {}
    for marker_index = 1, #marker_storage do
        if marker_storage[marker_index].zone_id == zone_id then
            markers_by_zone[#markers_by_zone + 1] = marker_storage[marker_index]
            if #markers_by_zone == 2 then
                break
            end
        end
    end
    return markers_by_zone[1],markers_by_zone[2]
end

function compile_zones()
    local compiled_zones = {}
    local zone_id_storage = get_all_zones_from_storage()
    for zone_index = 1, #zone_id_storage do
        local p1, p2 = get_markers_by_zone(zone_id_storage[zone_index], 2)
        p1 = p1.pos
        p2 = p2.pos
        local zone = {}
        zone.zone_id = zone_id_storage[zone_index]
        zone.zone_max = {x = math.max(p1.x, p2.x), y = math.max(p1.y, p2.y), z = math.max(p1.z, p2.z)}
        zone.zone_min = {x = math.min(p1.x, p2.x), y = math.min(p1.y, p2.y), z = math.min(p1.z, p2.z)}
        compiled_zones[#compiled_zones + 1] = zone
    end
    marker_storage = {}
    return compiled_zones
end

function save_zones(compiled_zones, append_flag)
    if not file.IsDir("player_tracker", "DATA") then
        file.CreateDir("player_tracker")
    end
    if append_flag == 1 and file.Exists("player_tracker/compiled_zones.json", "DATA") then
        local saved_zones = util.JSONToTable(file.Read("player_tracker/compiled_zones.json", "DATA"))
        for _, zone in ipairs(saved_zones) do
            compiled_zones[#compiled_zones + 1] = zone
        end
    end
    file.Write("player_tracker/compiled_zones.json", util.TableToJSON(compiled_zones))
end