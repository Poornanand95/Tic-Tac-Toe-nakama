--[[
  Server-authoritative Tic-Tac-Toe (module name = file name: tic_tac_toe).
  Lua 5.1 compatible (Nakama embedded VM).
]]

local nk = require("nakama")

local OPCODE_STATE = 1
local OPCODE_REJECT = 2
local OPCODE_MOVE = 3

local M = {}

local WIN_LINES = {
  { 1, 2, 3 },
  { 4, 5, 6 },
  { 7, 8, 9 },
  { 1, 4, 7 },
  { 2, 5, 8 },
  { 3, 6, 9 },
  { 1, 5, 9 },
  { 3, 5, 7 },
}

local function empty_board()
  return { 0, 0, 0, 0, 0, 0, 0, 0, 0 }
end

local function check_line_winner(board, a, b, c)
  local v = board[a]
  if v ~= 0 and v == board[b] and v == board[c] then
    return v
  end
  return 0
end

local function winner_if_any(board)
  for _, line in ipairs(WIN_LINES) do
    local w = check_line_winner(board, line[1], line[2], line[3])
    if w ~= 0 then
      return w
    end
  end
  return 0
end

local function board_full(board)
  for i = 1, 9 do
    if board[i] == 0 then
      return false
    end
  end
  return true
end

local function broadcast_state(dispatcher, state)
  local payload = nk.json_encode({
    board = state.board,
    status = state.status,
    current_turn_user_id = state.current_turn_user_id,
    player_x_id = state.player_x_id,
    player_o_id = state.player_o_id,
    winner_user_id = state.winner_user_id,
  })
  dispatcher.broadcast_message(OPCODE_STATE, payload, nil, nil)
end

function M.match_init(context, setupstate)
  local state = {
    board = empty_board(),
    status = "waiting",
    player_x_id = nil,
    player_o_id = nil,
    current_turn_user_id = nil,
    winner_user_id = nil,
  }

  if setupstate and setupstate.invited then
    local invited = setupstate.invited
    if #invited >= 1 and invited[1].presence then
      state.player_x_id = invited[1].presence.user_id
    end
    if #invited >= 2 and invited[2].presence then
      state.player_o_id = invited[2].presence.user_id
    end
    if state.player_x_id and state.player_o_id then
      state.status = "playing"
      state.current_turn_user_id = state.player_x_id
    end
  end

  local tick_rate = 5
  local label = nk.json_encode({ game = "ttt", mode = "classic" })
  return state, tick_rate, label
end

function M.match_join_attempt(context, dispatcher, tick, state, presence, metadata)
  local uid = presence.user_id

  if state.player_x_id and state.player_o_id then
    local allowed = (uid == state.player_x_id or uid == state.player_o_id)
    if allowed then
      return state, true, ""
    end
    return state, false, "not_invited"
  end

  if not state.player_x_id then
    state.player_x_id = uid
    return state, true, ""
  end

  if not state.player_o_id and uid ~= state.player_x_id then
    state.player_o_id = uid
    state.status = "playing"
    state.current_turn_user_id = state.player_x_id
    return state, true, ""
  end

  if uid == state.player_x_id or uid == state.player_o_id then
    return state, true, ""
  end

  return state, false, "match_full"
end

function M.match_join(context, dispatcher, tick, state, presences)
  for _, p in ipairs(presences) do
    local uid = p.user_id
    if not state.player_x_id then
      state.player_x_id = uid
    elseif not state.player_o_id and uid ~= state.player_x_id then
      state.player_o_id = uid
    end
  end

  if state.player_x_id and state.player_o_id and state.status == "waiting" then
    state.status = "playing"
    state.current_turn_user_id = state.player_x_id
  end

  broadcast_state(dispatcher, state)
  return state
end

function M.match_leave(context, dispatcher, tick, state, presences)
  if state.status == "finished" then
    return state
  end

  for _, p in ipairs(presences) do
    local uid = p.user_id
    if uid == state.player_x_id or uid == state.player_o_id then
      state.status = "finished"
      if uid == state.player_x_id and state.player_o_id then
        state.winner_user_id = state.player_o_id
      elseif uid == state.player_o_id and state.player_x_id then
        state.winner_user_id = state.player_x_id
      else
        state.winner_user_id = nil
      end
      break
    end
  end

  broadcast_state(dispatcher, state)
  return state
end

function M.match_loop(context, dispatcher, tick, state, messages)
  if state.status ~= "playing" then
    return state
  end

  for _, m in ipairs(messages) do
    if m.op_code == OPCODE_MOVE and m.data and m.data ~= "" then
      local sender_id = m.sender.user_id
      if sender_id ~= state.current_turn_user_id then
        dispatcher.broadcast_message(OPCODE_REJECT, nk.json_encode({ reason = "not_your_turn" }), { m.sender }, nil)
      else
        local ok, decoded = pcall(nk.json_decode, m.data)
        if ok and decoded and decoded.type == "move" and type(decoded.cell) == "number" then
          local cell = decoded.cell
          if cell < 0 or cell > 8 then
            dispatcher.broadcast_message(OPCODE_REJECT, nk.json_encode({ reason = "bad_cell" }), { m.sender }, nil)
          else
            local idx = cell + 1
            if state.board[idx] ~= 0 then
              dispatcher.broadcast_message(OPCODE_REJECT, nk.json_encode({ reason = "occupied" }), { m.sender }, nil)
            else
              local mark = (sender_id == state.player_x_id) and 1 or 2
              state.board[idx] = mark

              local w = winner_if_any(state.board)
              if w ~= 0 then
                state.status = "finished"
                state.winner_user_id = (w == 1) and state.player_x_id or state.player_o_id
                state.current_turn_user_id = nil
                broadcast_state(dispatcher, state)
              elseif board_full(state.board) then
                state.status = "finished"
                state.winner_user_id = nil
                state.current_turn_user_id = nil
                broadcast_state(dispatcher, state)
              else
                if state.current_turn_user_id == state.player_x_id then
                  state.current_turn_user_id = state.player_o_id
                else
                  state.current_turn_user_id = state.player_x_id
                end
                broadcast_state(dispatcher, state)
              end
            end
          end
        end
      end
    end
  end

  return state
end

function M.match_signal(context, dispatcher, tick, state, data)
  return state, ""
end

function M.match_terminate(context, dispatcher, tick, state, grace_seconds)
  return state
end

return M
