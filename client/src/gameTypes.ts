/** Authoritative snapshot from Nakama match (opcode 1). */
export interface MatchSnapshot {
  board: number[]
  status: string
  current_turn_user_id: string | null
  player_x_id: string | null
  player_o_id: string | null
  winner_user_id: string | null
}
