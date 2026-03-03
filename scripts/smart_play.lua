--[[
    Smart Play Button
    ================
    - Space to start/stop playback
    - If loop is active: start from loop start
    - If no loop: start from cursor position
    - During playback: stop as usual
    
    Assign to Space key for seamless workflow
--]]

local function main()
    -- Get current play state
    -- 0 = stopped, 1 = playing, 2 = paused, 5 = recording
    local play_state = reaper.GetPlayState()
    
    if play_state == 0 then
        -- Playback is stopped, start playback
        
        -- Check if loop is active
        local loop_active, loop_start, loop_end = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
        
        if loop_active and loop_start < loop_end then
            -- Loop is active: move cursor to loop start
            reaper.SetEditCurPos(loop_start, false, false)
        end
        
        -- Start playback
        reaper.OnPlayButton()
        
    else
        -- Playback is running or paused: stop it
        reaper.OnStopButton()
    end
end

-- Execute
main()
reaper.defer(function() end) -- Prevent UI update issues