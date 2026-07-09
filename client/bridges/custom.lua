if Config.Framework ~= "custom" and 
    not (Config.Framework == "auto" and not Framework) 
    then return end


Framework = {}
Framework.Name = "Custom"


Framework.GetPlayerJob = function ()
    -- Code your logic here
    -- It should return a string with the job name (not the readable label)
end