--[[
  Quantize & Set Velocity
  
  Description:
  Quantizes all selected MIDI notes to the grid and sets their velocity to 107.
  Works in the MIDI Editor.
  
  Installation:
  1. Save to REAPER/Scripts/midi/
  2. Actions → Show action list → New action → Load ReaScript
  3. Assign keyboard shortcut
  
  Author: Claudette (PicoClaw)
  License: MIT
]]

function main()
    -- Get active MIDI editor
    local editor = reaper.MIDIEditor_GetActive()
    if not editor then
        reaper.ShowMessageBox("No MIDI editor open!", "Error", 0)
        return
    end
    
    -- Get take from editor
    local take = reaper.MIDIEditor_GetTake(editor)
    if not take then
        reaper.ShowMessageBox("No take in MIDI editor!", "Error", 0)
        return
    end
    
    -- Start undo block
    reaper.Undo_BeginBlock()
    
    -- Quantize using REAPER's built-in quantize command
    -- Command ID 40454 = Quantize selected notes to grid
    reaper.MIDIEditor_LastFocused_OnCommand(40454, false)
    
    -- Set velocity to 107 for all selected notes
    local target_velocity = 107
    local note_idx = -1
    local notes_modified = 0
    
    while true do
        -- Get next selected note
        note_idx = reaper.MIDI_EnumSelNotes(take, note_idx)
        if note_idx == -1 then break end
        
        -- Get note details
        local retval, selected, muted, start_ppq, end_ppq, chan, pitch, vel = 
            reaper.MIDI_GetNote(take, note_idx)
        
        if retval then
            -- Set velocity to 107
            reaper.MIDI_SetNote(take, note_idx, selected, muted, start_ppq, end_ppq, chan, pitch, target_velocity, true)
            notes_modified = notes_modified + 1
        end
    end
    
    -- End undo block
    reaper.Undo_EndBlock("Quantize and set velocity to 107", -1)
    
    -- Sort MIDI data after modifications
    reaper.MIDI_Sort(take)
    
    -- Feedback
    if notes_modified > 0 then
        reaper.ShowConsoleMsg(string.format("Quantized %d note(s), velocity set to %d\n", notes_modified, target_velocity))
    else
        reaper.ShowConsoleMsg("No notes selected!\n")
    end
end

-- Execute
reaper.defer(main)