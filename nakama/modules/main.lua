--[[
  Bootstrap: matchmaker hook creates authoritative tic-tac-toe matches.
]]

local nk = require("nakama")

nk.register_matchmaker_matched(function(context, matched_users)
  for _, entry in ipairs(matched_users) do
    local presence = entry.presence
    nk.logger_info(string.format("Matchmaker: user_id=%s username=%s", presence.user_id, presence.username))
  end

  local match_id, err = nk.match_create("tic_tac_toe", { invited = matched_users })
  if err then
    nk.logger_error(string.format("match_create failed: %s", err))
    error(err)
  end
  nk.logger_info(string.format("Created match %s", match_id))
  return match_id
end)
