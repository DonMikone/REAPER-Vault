--[[
    Create Bus from Selected Tracks
    ===============================
    - Creates a new bus track
    - Routes all selected tracks to this bus (removing master send)
    - Makes the bus a parent folder with selected tracks as children
    - Applies random color to bus and all children
    
    Classic "Group to Bus" workflow from other DAWs
--]]

-- Generate random color (returns REAPER color integer)
local function random_color()
    local r = math.random(50, 255)
    local g = math.random(50, 255)
    local b = math.random(50, 255)
    -- REAPER uses BGR format with alpha: 0xBBGGRR | 0x01000000
    return (b << 16) | (g << 8) | r | 0x01000000
end

local function main()
    -- Get selected tracks
    local selected_count = reaper.CountSelectedTracks(0)
    
    if selected_count == 0 then
        reaper.ShowMessageBox("Keine Tracks ausgewählt!\n\nBitte Tracks auswählen und erneut versuchen.", "Create Bus", 0)
        return
    end
    
    -- Generate random color for this bus group
    local color = random_color()
    
    -- Store selected tracks
    local selected_tracks = {}
    local first_track_idx = math.huge
    
    for i = 0, selected_count - 1 do
        local track = reaper.GetSelectedTrack(0, i)
        local track_idx = reaper.GetMediaTrackInfo_Value(track, "IP_TRACKNUMBER")
        table.insert(selected_tracks, track)
        if track_idx < first_track_idx then
            first_track_idx = track_idx
        end
    end
    
    -- Create new bus track at position of first selected track
    reaper.InsertTrackAtIndex(first_track_idx - 1, false)
    local bus_track = reaper.GetTrack(0, first_track_idx - 1)
    
    -- Name the bus
    reaper.GetSetMediaTrackInfo_String(bus_track, "P_NAME", "Bus", true)
    
    -- Set bus color
    reaper.SetMediaTrackInfo_Value(bus_track, "I_CUSTOMCOLOR", color)
    
    -- Set bus as folder parent
    reaper.SetMediaTrackInfo_Value(bus_track, "I_FOLDERDEPTH", 1)
    
    -- Process selected tracks
    for i, track in ipairs(selected_tracks) do
        -- Apply same color to child track
        reaper.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", color)
        
        -- Remove master send
        reaper.SetMediaTrackInfo_Value(track, "B_MAINSEND", 0)
        
        -- Create send to bus (audio channels 1-2)
        local send_idx = reaper.CreateTrackSend(track, bus_track)
        
        -- Set send to use channels 1-2
        reaper.SetTrackSendInfo_Value(track, 0, send_idx, "I_SRCCHAN", 0)    -- Source: 1-2
        reaper.SetTrackSendInfo_Value(track, 0, send_idx, "I_DSTCHAN", 0)    -- Dest: 1-2
        
        -- Set track as folder child (only for the first one, others follow)
        if i == 1 then
            reaper.SetMediaTrackInfo_Value(track, "I_FOLDERDEPTH", -1)
        else
            reaper.SetMediaTrackInfo_Value(track, "I_FOLDERDEPTH", 0)
        end
    end
    
    -- Select the bus track
    reaper.SetOnlyTrackSelected(bus_track)
    
    -- Feedback
    reaper.ShowConsoleMsg(string.format("Bus erstellt: %d Tracks geroutet\n", selected_count))
end

-- Execute with undo
reaper.Undo_BeginBlock2(0)
main()
reaper.Undo_EndBlock2(0, "Create bus from selected tracks", -1)