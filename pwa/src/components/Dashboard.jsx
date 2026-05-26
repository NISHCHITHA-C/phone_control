import { useGoals } from '../contexts/GoalsContext.jsx'
import { CATEGORIES } from '../services/categories.js'
import { useNavigate } from 'react-router-dom'

export default function Dashboard() {
  const { activeGoal, sessions, goals } = useGoals()
  const navigate = useNavigate()

  const today = new Date(); today.setHours(0,0,0,0)
  const todaySessions = sessions.filter(s => s.ts >= today.getTime())
  const aligned = todaySessions.filter(s => s.aligned)
  const blocked = todaySessions.filter(s => !s.aligned)
  const totalMins = Math.round(todaySessions.reduce((a, s) => a + (s.duration || 0), 0) / 60)
  const pct = todaySessions.length ? Math.round(aligned.length / todaySessions.length * 100) : 100

  // Category breakdown
  const catBreakdown = {}
  todaySessions.forEach(s => { if (s.category) catBreakdown[s.category] = (catBreakdown[s.category] || 0) + 1 })

  // Streak (consecutive days with sessions)
  const streak = calcStreak(sessions)

  return (
    <div>
      <div className="page-header">
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <h2>FocusFlow</h2>
          <div style={{ fontSize: 22 }}>🔥 {streak}d</div>
        </div>
      </div>

      <div style={{ padding: '0 16px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        {/* Active goal card */}
        {activeGoal ? (
          <div className="card" style={{ border: `1px solid ${activeGoal.color}33`, background: activeGoal.color + '0d' }} onClick={() => navigate('/goals')}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <div style={{ fontSize: 36 }}>{activeGoal.emoji}</div>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 12, color: 'var(--text2)', marginBottom: 2, textTransform: 'uppercase', letterSpacing: '0.5px', fontWeight: 600 }}>Active Goal</div>
                <div style={{ fontWeight: 700, fontSize: 17 }}>{activeGoal.title}</div>
                <div style={{ color: 'var(--text2)', fontSize: 13 }}>{activeGoal.description}</div>
              </div>
              <div style={{ color: 'var(--text3)' }}>›</div>
            </div>
          </div>
        ) : (
          <div className="card" style={{ border: '1px dashed var(--purple)', cursor: 'pointer' }} onClick={() => navigate('/goals')}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 10, color: 'var(--purple-light)' }}>
              <div style={{ fontSize: 22 }}>＋</div>
              <div style={{ fontWeight: 600 }}>Set your first goal to get started</div>
            </div>
          </div>
        )}

        {/* Stats grid */}
        <div className="stats-grid fade-up">
          <div className="stat-card">
            <div style={{ fontSize: 20, marginBottom: 4 }}>🧠</div>
            <div className="stat-value" style={{ color: 'var(--purple-light)' }}>{pct}%</div>
            <div className="stat-label">Goal aligned</div>
          </div>
          <div className="stat-card">
            <div style={{ fontSize: 20, marginBottom: 4 }}>⚡</div>
            <div className="stat-value" style={{ color: 'var(--green)' }}>{aligned.length}</div>
            <div className="stat-label">Aligned sessions</div>
          </div>
          <div className="stat-card">
            <div style={{ fontSize: 20, marginBottom: 4 }}>🛡️</div>
            <div className="stat-value" style={{ color: 'var(--red)' }}>{blocked.length}</div>
            <div className="stat-label">Redirected today</div>
          </div>
          <div className="stat-card">
            <div style={{ fontSize: 20, marginBottom: 4 }}>⏱️</div>
            <div className="stat-value" style={{ color: 'var(--blue)' }}>{totalMins}m</div>
            <div className="stat-label">Watch time</div>
          </div>
        </div>

        {/* Intention gate CTA */}
        <div className="card" style={{ background: 'linear-gradient(135deg, #7c3aed22, #3b82f622)' }}>
          <div style={{ fontWeight: 700, fontSize: 16, marginBottom: 6 }}>🔮 Before You Scroll</div>
          <div style={{ color: 'var(--text2)', fontSize: 14, marginBottom: 14 }}>
            Going to watch YouTube or Instagram? Set your intention first — check content against your goals.
          </div>
          <button className="btn btn-primary btn-full" onClick={() => navigate('/focus')}>
            Launch Intention Gate
          </button>
        </div>

        {/* Recent sessions */}
        <div>
          <div style={{ fontWeight: 700, fontSize: 17, marginBottom: 10 }}>Recent Activity</div>
          {todaySessions.length === 0 ? (
            <div style={{ textAlign: 'center', padding: '32px 0', color: 'var(--text2)', fontSize: 14 }}>
              <div style={{ fontSize: 36, marginBottom: 8 }}>🌱</div>
              No sessions today — start a focus session!
            </div>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              {todaySessions.slice(0, 8).map(s => (
                <SessionRow key={s.id} session={s} />
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

function SessionRow({ session }) {
  const cat = CATEGORIES.find(c => c.id === session.category)
  return (
    <div className="card-sm" style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
      <div style={{ fontSize: 20 }}>{session.aligned ? '✅' : '🔄'}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div className="truncate" style={{ fontWeight: 500, fontSize: 14 }}>{session.title || 'Watch session'}</div>
        <div style={{ color: 'var(--text2)', fontSize: 12 }}>
          {cat ? `${cat.emoji} ${cat.label}` : 'Unknown'} · {session.platform || 'Web'}
        </div>
      </div>
      <div style={{ fontSize: 11, fontWeight: 600, color: session.aligned ? 'var(--green)' : 'var(--orange)', flexShrink: 0 }}>
        {session.aligned ? 'Aligned' : 'Redirected'}
      </div>
    </div>
  )
}

function calcStreak(sessions) {
  if (!sessions.length) return 0
  const days = new Set(sessions.map(s => {
    const d = new Date(s.ts); d.setHours(0,0,0,0); return d.getTime()
  }))
  let streak = 0, d = new Date(); d.setHours(0,0,0,0)
  while (days.has(d.getTime())) {
    streak++; d.setDate(d.getDate() - 1)
  }
  return streak
}
