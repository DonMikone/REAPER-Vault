--[[
    Loop Around Selected Items
    ========================
    Creates a loop around selected items, aligned to bars
    - If no items selected: shows message and exits
    - Aligns loop start/end to nearest bar boundaries
    - Enables loop playback if not already active
    
    Useful for quickly looping a section for editing/previewing
--]]

local function main()
    -- Check if any items are selected
    local selected_count = reaper.CountSelectedMediaItems(0)
    
    if selected_count == 0 then
        reaper.ShowMessageBox("Keine Items ausgewählt!\n\nBitte Items auswählen und erneut versuchen.", "Loop Around Items", 0)
        return
    end
    
    -- Find the bounding box of all selected items
    local min_start = math.huge
    local max_end = -math.huge
    
    for i = 0, selected_count - 1 do
        local item = reaper.GetSelectedMediaItem(0, i)
        local start_pos = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
        local length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
        local end_pos = start_pos + length
        
        if start_pos < min_start then min_start = start_pos end
        if end_pos > max_end then max_end = end_pos end
    end
    
    -- Get time signature for bar alignment
    local _, measures, cml, fullbeats, cml_out = reaper.TimeMap2_timeToBeats(0, min_start)
    
    -- Snap to bar boundaries
    -- Find the bar that contains min_start, then snap to the beginning of that bar
    local bar_start_beats = math.floor(fullbeats / cml) * cml
    local loop_start = reaper.TimeMap2_beatsToTime(0, bar_start_beats)
    
    -- For the end, snap to the beginning of the NEXT bar after max_end
    _, _, _, fullbeats, cml_out = reaper.TimeMap2_timeToBeats(0, max_end)
    local bar_end_beats = (math.floor(fullbeats / cml) + 1) * cml
    local loop_end = reaper.TimeMap2_beatsToTime(0, bar_end_beats)
    
    -- Get current loop state
    local loop_active, old_start, old_end = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
    
    -- Set loop range and enable it
    reaper.GetSet_LoopTimeRange(true, false, loop_start, loop_end, true)
    
    -- Move edit cursor to loop start
    reaper.SetEditCurPos(loop_start, false, false)
    
    -- Show feedback
    local loop_length = loop_end - loop_start
    local loop_bars = math.round(loop_length / (60 / reaper.Master_GetTempo() * cml))
    reaper.ShowConsoleMsg(string.format("Loop gesetzt: %.2f - %.2f (%.1f Bars)\n", loop_start, loop_end, loop_bars))
end

-- Math.round helper
function math.round(num)
    return math.floor(num + 0.5)
end

-- Execute with undo
reaper.Undo_BeginBlock2(0)
main()
reaper.Undo_EndBlock2(0, "Loop around selected items", -1)