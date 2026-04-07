import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { Client } from '@heroiclabs/nakama-js'
import type { Socket } from '@heroiclabs/nakama-js'
import type { MatchmakerMatched } from '@heroiclabs/nakama-js'
import type { MatchSnapshot } from './gameTypes'
import './App.css'

const OPCODE_STATE = 1
const OPCODE_MOVE = 3

function getOrCreateDeviceId(): string {
  const key = 'ttt_device_id'
  let id = localStorage.getItem(key)
  if (!id) {
    id = crypto.randomUUID()
    localStorage.setItem(key, id)
  }
  return id
}

function decodeMatchData(data: Uint8Array): string {
  return new TextDecoder().decode(data)
}

export default function App() {
  const [status, setStatus] = useState<string>('offline')
  const [error, setError] = useState<string | null>(null)
  const [snapshot, setSnapshot] = useState<MatchSnapshot | null>(null)
  const [userId, setUserId] = useState<string | null>(null)
  const sessionRef = useRef<{ user_id?: string } | null>(null)
  const socketRef = useRef<Socket | null>(null)
  const matchIdRef = useRef<string | null>(null)
  const clientRef = useRef<Client | null>(null)

  const nakama = useMemo(() => {
    const host = import.meta.env.VITE_NAKAMA_HOST ?? '127.0.0.1'
    const port = import.meta.env.VITE_NAKAMA_PORT ?? '7350'
    const serverKey = import.meta.env.VITE_NAKAMA_SERVER_KEY ?? 'defaultkey'
    const useSSL = import.meta.env.VITE_NAKAMA_USE_SSL === 'true'
    return { host, port, serverKey, useSSL }
  }, [])

  const connect = useCallback(async () => {
    setError(null)
    setStatus('connecting')
    try {
      const client = new Client(nakama.serverKey, nakama.host, nakama.port, nakama.useSSL)
      clientRef.current = client
      const deviceId = getOrCreateDeviceId()
      const session = await client.authenticateDevice(deviceId, true)
      sessionRef.current = session
      setUserId(session.user_id ?? null)

      const socket = client.createSocket(nakama.useSSL)
      socketRef.current = socket

      socket.onmatchdata = (md) => {
        if (md.op_code === OPCODE_STATE) {
          try {
            const json = decodeMatchData(md.data)
            const next = JSON.parse(json) as MatchSnapshot
            setSnapshot(next)
          } catch {
            setError('Invalid match state payload')
          }
        }
      }

      socket.onmatchmakermatched = async (matched: MatchmakerMatched) => {
        try {
          matchIdRef.current = matched.match_id
          await socket.joinMatch(matched.match_id, matched.token)
          setStatus('in_match')
        } catch (e) {
          setError(e instanceof Error ? e.message : 'Join match failed')
          setStatus('connected')
        }
      }

      await socket.connect(session, true)
      setStatus('connected')
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Connection failed')
      setStatus('offline')
    }
  }, [nakama.host, nakama.port, nakama.serverKey, nakama.useSSL])

  const findMatch = useCallback(async () => {
    const socket = socketRef.current
    if (!socket) return
    setError(null)
    setStatus('queued')
    setSnapshot(null)
    try {
      await socket.addMatchmaker('*', 2, 2, { game: 'ttt' })
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Matchmaker failed')
      setStatus('connected')
    }
  }, [])

  const sendMove = useCallback(
    async (cell: number) => {
      const socket = socketRef.current
      const matchId = matchIdRef.current
      if (!socket || !matchId) return
      const payload = JSON.stringify({ type: 'move', cell })
      await socket.sendMatchState(matchId, OPCODE_MOVE, payload)
    },
    []
  )

  useEffect(() => {
    return () => {
      const socket = socketRef.current
      const mid = matchIdRef.current
      if (socket && mid) {
        socket.leaveMatch(mid).catch(() => {})
      }
      socketRef.current?.disconnect(true)
    }
  }, [])

  const myTurn =
    snapshot &&
    snapshot.status === 'playing' &&
    snapshot.current_turn_user_id &&
    userId &&
    snapshot.current_turn_user_id === userId

  return (
    <div className="app">
      <header className="header">
        <h1>Tic-Tac-Toe</h1>
        <p className="tagline">Server-authoritative · Nakama</p>
      </header>

      {error && <p className="banner error">{error}</p>}

      <section className="panel">
        <p className="status">
          Status: <strong>{status}</strong>
        </p>
        <div className="actions">
          {status === 'offline' && (
            <button type="button" onClick={connect}>
              Connect
            </button>
          )}
          {(status === 'connected' || status === 'queued') && (
            <button type="button" onClick={findMatch} disabled={status === 'queued'}>
              {status === 'queued' ? 'Finding opponent…' : 'Find match'}
            </button>
          )}
        </div>
        <p className="hint">
          Run Docker from the repo root (<code>docker compose up</code>), then connect.
        </p>
      </section>

      {snapshot && (
        <section className="board-wrap" aria-live="polite">
          <p className="match-meta">
            {snapshot.status === 'waiting' && 'Waiting for opponent…'}
            {snapshot.status === 'playing' && (
              <>
                {myTurn ? 'Your turn' : "Opponent's turn"} · You are{' '}
                {userId === snapshot.player_x_id ? 'X' : userId === snapshot.player_o_id ? 'O' : '?'}
              </>
            )}
            {snapshot.status === 'finished' && (
              <>
                {snapshot.winner_user_id == null && 'Draw.'}
                {snapshot.winner_user_id === userId && 'You won.'}
                {snapshot.winner_user_id && snapshot.winner_user_id !== userId && 'You lost.'}
              </>
            )}
          </p>
          <div className="grid" role="grid">
            {snapshot.board.map((cell, i) => (
              <button
                key={i}
                type="button"
                className="cell"
                disabled={
                  snapshot.status !== 'playing' ||
                  !myTurn ||
                  cell !== 0
                }
                onClick={() => sendMove(i)}
                aria-label={`Cell ${i + 1}`}
              >
                {cell === 0 ? '' : cell === 1 ? 'X' : 'O'}
              </button>
            ))}
          </div>
        </section>
      )}
    </div>
  )
}
