import { useState, useEffect, useRef } from 'react'
import { useGoals } from '../contexts/GoalsContext.jsx'
import { CATEGORIES, detectCategory } from '../services/categories.js'
import { analyzeIntention } from '../services/aiService.js'

const PLATFORMS = [
  { id: 'youtube', label: 'YouTube', emoji: '▶️', color: '#ff0000', url: 'https://youtube.com' },
  { id: 'instagram', label: 'Instagram', emoji: '📸', color: '#e1306c', url: 'https://instagram.com' },
  { id: 'tiktok', label: 'TikTok', emoji: '🎵', color: '#010101', url: 'https://tiktok.com' },
]

export default function FocusMode() {
  const { activeGoal, addSession, settings } = useGoals()
  const [phase, setPhase] = useState('gate') // gate | check | timer | done
  const [platform, setPlatform] = useState(null)
  const [intention, setIntention] = useState('')
  const [analysis, setAnalysis] = useState(null)
  const [analyzing, setAnalyzing] = useState(false)
  const [elapsed, setElapsed] = useState(0)
  const [timerRunning, setTimerRunning] = useState(false)
  const timerRef = useRef(null)
  const startRef = useRef(null)

  useEffect(() => {
    if (timerRunning) {
      startRef.current = Date.now() - elapsed * 1000
      timerRef.current = setInterval(() => {
        setElapsed(Math.floor((Date.now() - startRef.current) / 1000))
      }, 1000)
    } else {
      clearInterval(timerRef.current)
    }
    return () => clearInterval(timerRef.current)
  }, [timerRunning])

  const handleCheck = async () => {
    if (!intention.trim()) return
    setAnalyzing(true)
    let result
    try {
      if (activeGoal) {
        result = await analyzeIntention(intention, activeGoal, settings.claudeKey)
      } else {
        result = { aligned: true, reason: 'No active goal set — proceed mindfully.' }
      }
    } catch {
      result = { aligned: true, reason: 'Could not analyze — proceed mindfully and stay focused.' }
    } finally {
      setAnalyzing(false)
    }
    setAnalysis(result)
    setPhase('check')
  }

  const handleProceed = () => {
    setPhase('timer')
    setTimerRunning(true)
  }

  const handleDone = () => {
    setTimerRunning(false)
    const cat = detectCategory(intention)
    const aligned = analysis?.aligned ?? true
    addSession({
      title: intention,
      platform: platform?.id || 'web',
      category: cat?.id,
      aligned,
      duration: elapsed,
      analysis: analysis?.reason,
    })
    setPhase('done')
  }

  const reset = () => {
    setPhase('gate')
    setPlatform(null)
    setIntention('')
    setAnalysis(null)
    setElapsed(0)
    setTimerRunning(false)
  }

  const fmt = (s) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`

  if (phase === 'gate') return <GatePhase platform={platform} setPlatform={setPlatform} intention={intention} setIntention={setIntention} onCheck={handleCheck} analyzing={analyzing} activeGoal={activeGoal} />
  if (phase === 'check') return <CheckPhase analysis={analysis} intention={intention} platform={platform} onProceed={handleProceed} onBack={reset} />
  if (phase === 'timer') return <TimerPhase elapsed={elapsed} fmt={fmt} platform={platform} intention={intention} onDone={handleDone} onPause={() => setTimerRunning(r => !r)} running={timerRunning} />
  if (phase === 'done') return <DonePhase elapsed={elapsed} fmt={fmt} analysis={analysis} onReset={reset} />
}

function GatePhase({ platform, setPlatform, intention, setIntention, onCheck, analyzing, activeGoal }) {
  return (
    <div>
      <div className="page-header">
        <h2>🔮 Intention Gate</h2>
        <p style={{ color: 'var(--text2)', fontSize: 14, marginTop: 4 }}>Set your intention before scrolling.</p>
      </div>
      <div style={{ padding: '8px 16px', display: 'flex', flexDirection: 'column', gap: 20 }}>
        {activeGoal && (
          <div className="card" style={{ border: `1px solid ${activeGoal.color}33`, background: activeGoal.color + '0d' }}>
            <div style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
              <span style={{ fontSize: 28 }}>{activeGoal.emoji}</span>
              <div>
                <div style={{ fontWeight: 600 }}>{activeGoal.title}</div>
                <div style={{ fontSize: 12, color: 'var(--text2)' }}>Your active goal</div>
              </div>
            </div>
          </div>
        )}

        <div>
          <div style={{ fontWeight: 600, marginBottom: 10, fontSize: 15 }}>Where are you going?</div>
          <div style={{ display: 'flex', gap: 10 }}>
            {PLATFORMS.map(p => (
              <button key={p.id} onClick={() => setPlatform(p)} style={{
                flex: 1, padding: '14px 8px', borderRadius: 14, border: `2px solid ${platform?.id === p.id ? p.color : 'var(--border)'}`,
                background: platform?.id === p.id ? p.color + '1a' : 'var(--card)', cursor: 'pointer',
                display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
                WebkitTapHighlightColor: 'transparent', transition: 'all 0.15s'
              }}>
                <div style={{ fontSize: 24 }}>{p.emoji}</div>
                <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--text)' }}>{p.label}</div>
              </button>
            ))}
          </div>
        </div>

        <div>
          <div style={{ fontWeight: 600, marginBottom: 8, fontSize: 15 }}>What do you want to watch or learn?</div>
          <textarea
            className="input"
            style={{ resize: 'none', height: 90, fontFamily: 'inherit' }}
            placeholder="e.g. 'React hooks tutorial', 'Chest workout for beginners', 'How to start a business'..."
            value={intention}
            onChange={e => setIntention(e.target.value)}
          />
          <div style={{ fontSize: 12, color: 'var(--text3)', marginTop: 6 }}>
            Be specific — the more detail, the better the analysis
          </div>
        </div>

        <button
          className="btn btn-primary btn-full"
          style={{ fontSize: 17, height: 54 }}
          onClick={onCheck}
          disabled={!intention.trim() || analyzing}
        >
          {analyzing ? (
            <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <span className="spinner" style={{ display: 'inline-block', width: 16, height: 16, border: '2px solid rgba(255,255,255,0.3)', borderTopColor: '#fff', borderRadius: '50%' }} />
              Analyzing...
            </span>
          ) : 'Check My Intention →'}
        </button>

        <div style={{ textAlign: 'center', color: 'var(--text3)', fontSize: 13 }}>
          Taking 5 seconds to set your intention reduces mindless scrolling by 40%
        </div>
      </div>
    </div>
  )
}

function CheckPhase({ analysis, intention, platform, onProceed, onBack }) {
  const aligned = analysis?.aligned
  return (
    <div style={{ height: '100dvh', display: 'flex', flexDirection: 'column', padding: '0 16px' }}>
      <div style={{ paddingTop: 'calc(env(safe-area-inset-top, 44px) + 20px)', flex: 1, display: 'flex', flexDirection: 'column', gap: 24, justifyContent: 'center' }}>
        <div style={{ textAlign: 'center' }}>
          <div style={{ fontSize: 72 }}>{aligned ? '✅' : '⚠️'}</div>
          <h2 style={{ marginTop: 16 }}>{aligned ? 'Goal Aligned!' : 'Off Track'}</h2>
        </div>

        <div className="card" style={{ border: `1px solid ${aligned ? 'var(--green)' : 'var(--orange)'}33`, background: aligned ? 'var(--green-dim)' : 'rgba(249,115,22,0.08)' }}>
          <div style={{ fontSize: 13, color: 'var(--text2)', marginBottom: 6, fontWeight: 600 }}>YOUR INTENTION</div>
          <div style={{ fontSize: 15 }}>"{intention}"</div>
        </div>

        <div className="card">
          <div style={{ fontSize: 13, color: 'var(--text2)', marginBottom: 6, fontWeight: 600 }}>AI ANALYSIS</div>
          <div style={{ fontSize: 15, lineHeight: 1.6 }}>{analysis?.reason}</div>
          {analysis?.suggestion && (
            <div style={{ marginTop: 12, padding: 12, background: 'var(--bg3)', borderRadius: 10 }}>
              <div style={{ fontSize: 12, color: 'var(--purple-light)', fontWeight: 600, marginBottom: 4 }}>💡 TRY INSTEAD</div>
              <div style={{ fontSize: 14 }}>{analysis.suggestion}</div>
            </div>
          )}
        </div>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          {aligned ? (
            <button className="btn btn-primary btn-full" style={{ height: 54 }} onClick={onProceed}>
              {platform ? `Open ${platform.label} + Start Timer →` : 'Start Watching + Timer →'}
            </button>
          ) : (
            <>
              <button className="btn btn-secondary btn-full" style={{ height: 54, color: 'var(--orange)' }} onClick={onProceed}>
                Watch Anyway (I understand)
              </button>
              <button className="btn btn-primary btn-full" style={{ height: 54 }} onClick={onBack}>
                ← Update My Intention
              </button>
            </>
          )}
        </div>
      </div>

      {platform && (
        <div style={{ paddingBottom: 'calc(env(safe-area-inset-bottom, 34px) + 12px)', textAlign: 'center' }}>
          <a href={platform.url} target="_blank" rel="noopener noreferrer" style={{ color: 'var(--text2)', fontSize: 14, textDecoration: 'none' }}>
            Open {platform.label} in browser ↗
          </a>
        </div>
      )}
    </div>
  )
}

function TimerPhase({ elapsed, fmt, platform, intention, onDone, onPause, running }) {
  const radius = 90, circ = 2 * Math.PI * radius
  const maxSecs = 3600
  const prog = Math.min(elapsed / maxSecs, 1)

  return (
    <div style={{ height: '100dvh', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 32, padding: '0 20px', background: 'var(--bg)' }}>
      <div style={{ textAlign: 'center' }}>
        <div style={{ fontSize: 15, color: 'var(--text2)', marginBottom: 6 }}>Watching on {platform?.label || 'device'}</div>
        <div className="truncate" style={{ fontWeight: 600, fontSize: 17, maxWidth: 300 }}>"{intention}"</div>
      </div>

      <div className="focus-ring-container">
        <svg width="220" height="220">
          <circle className="progress-ring-bg" cx="110" cy="110" r={radius} strokeWidth="10" />
          <circle className="progress-ring-fill" cx="110" cy="110" r={radius} strokeWidth="10"
            strokeDasharray={circ} strokeDashoffset={circ * (1 - prog)} />
        </svg>
        <div className="focus-timer">
          <div className="focus-timer-num">{fmt(elapsed)}</div>
          <div className="focus-timer-label">{running ? 'watching' : 'paused'}</div>
        </div>
      </div>

      <div style={{ display: 'flex', gap: 12, width: '100%', maxWidth: 320 }}>
        <button className="btn btn-secondary" style={{ flex: 1, height: 52 }} onClick={onPause}>
          {running ? '⏸ Pause' : '▶ Resume'}
        </button>
        <button className="btn btn-primary" style={{ flex: 1, height: 52 }} onClick={onDone}>
          Done ✓
        </button>
      </div>

      <div style={{ fontSize: 13, color: 'var(--text3)', textAlign: 'center' }}>
        The timer helps you stay aware of how long you've been watching
      </div>
    </div>
  )
}

function DonePhase({ elapsed, fmt, analysis, onReset }) {
  const mins = Math.floor(elapsed / 60)
  return (
    <div style={{ height: '100dvh', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 24, padding: '0 24px', background: 'var(--bg)' }}>
      <div style={{ fontSize: 72 }}>🎉</div>
      <div style={{ textAlign: 'center' }}>
        <h2>Session Complete!</h2>
        <div style={{ color: 'var(--text2)', marginTop: 8 }}>You watched for {fmt(elapsed)}</div>
      </div>
      <div className="card" style={{ width: '100%', maxWidth: 340 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between' }}>
          <div style={{ textAlign: 'center' }}>
            <div style={{ fontSize: 28, fontWeight: 700 }}>{mins}</div>
            <div style={{ fontSize: 12, color: 'var(--text2)' }}>Minutes</div>
          </div>
          <div style={{ textAlign: 'center' }}>
            <div style={{ fontSize: 28 }}>{analysis?.aligned ? '✅' : '⚠️'}</div>
            <div style={{ fontSize: 12, color: 'var(--text2)' }}>{analysis?.aligned ? 'Aligned' : 'Off-track'}</div>
          </div>
          <div style={{ textAlign: 'center' }}>
            <div style={{ fontSize: 28 }}>💾</div>
            <div style={{ fontSize: 12, color: 'var(--text2)' }}>Logged</div>
          </div>
        </div>
      </div>
      <button className="btn btn-primary btn-full" style={{ maxWidth: 340, height: 52 }} onClick={onReset}>
        New Session
      </button>
    </div>
  )
}
