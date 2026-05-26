import { useState, useEffect } from 'react'
import { useGoals } from '../contexts/GoalsContext.jsx'
import { getSuggestions } from '../services/aiService.js'
import { CATEGORIES } from '../services/categories.js'
import { useNavigate } from 'react-router-dom'

export default function Suggestions() {
  const { activeGoal, settings } = useGoals()
  const [suggestions, setSuggestions] = useState([])
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState(null)
  const [filter, setFilter] = useState(null)
  const navigate = useNavigate()

  const load = async () => {
    if (!activeGoal) return
    setLoading(true); setError(null)
    try {
      const res = await getSuggestions(activeGoal, settings.claudeKey)
      setSuggestions(res)
    } catch {
      setError('Could not load suggestions. Check your Claude API key in Settings.')
    }
    setLoading(false)
  }

  useEffect(() => { load() }, [activeGoal?.id])

  const filtered = filter ? suggestions.filter(s => s.category === filter) : suggestions
  const cats = [...new Set(suggestions.map(s => s.category))].filter(Boolean)

  return (
    <div>
      <div className="page-header">
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <h2>For You ✨</h2>
          <button onClick={load} style={{ background: 'none', border: 'none', color: 'var(--purple-light)', fontSize: 22, cursor: 'pointer' }}>↻</button>
        </div>
      </div>

      <div style={{ padding: '0 16px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        {!activeGoal ? (
          <div style={{ textAlign: 'center', padding: '40px 0' }}>
            <div style={{ fontSize: 48, marginBottom: 12 }}>✨</div>
            <div style={{ fontWeight: 700, fontSize: 18, marginBottom: 8 }}>Set a Goal First</div>
            <div style={{ color: 'var(--text2)', fontSize: 14, marginBottom: 20 }}>Suggestions are personalized to your active goal.</div>
            <button className="btn btn-primary" onClick={() => navigate('/goals')}>Set My Goal →</button>
          </div>
        ) : (
          <>
            <div className="card" style={{ border: `1px solid ${activeGoal.color}33`, background: activeGoal.color + '0d', padding: '12px 14px' }}>
              <div style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
                <span style={{ fontSize: 24 }}>{activeGoal.emoji}</span>
                <div>
                  <div style={{ fontWeight: 600, fontSize: 14 }}>Curated for: {activeGoal.title}</div>
                  <div style={{ fontSize: 12, color: 'var(--text2)' }}>{suggestions.length} recommendations ready</div>
                </div>
              </div>
            </div>

            {cats.length > 0 && (
              <div style={{ display: 'flex', gap: 8, overflowX: 'auto', paddingBottom: 4 }}>
                <button onClick={() => setFilter(null)} className={`chip ${!filter ? 'chip-active' : 'chip-purple'}`} style={{ whiteSpace: 'nowrap', cursor: 'pointer', border: 'none' }}>All</button>
                {cats.map(id => {
                  const cat = CATEGORIES.find(c => c.id === id)
                  return cat ? (
                    <button key={id} onClick={() => setFilter(filter === id ? null : id)}
                      className={`chip ${filter === id ? 'chip-active' : 'chip-purple'}`}
                      style={{ whiteSpace: 'nowrap', cursor: 'pointer', border: 'none' }}>
                      {cat.emoji} {cat.label}
                    </button>
                  ) : null
                })}
              </div>
            )}

            {loading ? (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                {[1,2,3].map(i => <div key={i} className="shimmer-card" style={{ height: 130 }} />)}
              </div>
            ) : error ? (
              <div className="card" style={{ textAlign: 'center', padding: '24px' }}>
                <div style={{ fontSize: 36, marginBottom: 8 }}>⚠️</div>
                <div style={{ color: 'var(--text2)', fontSize: 14, marginBottom: 16 }}>{error}</div>
                <button className="btn btn-secondary" onClick={load}>Try Again</button>
              </div>
            ) : filtered.length === 0 ? (
              <div style={{ textAlign: 'center', padding: '32px 0', color: 'var(--text2)' }}>No suggestions yet — tap ↻ to refresh</div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                {filtered.map(s => <SuggestionCard key={s.id} suggestion={s} />)}
              </div>
            )}

            {!settings.claudeKey && (
              <div className="card" style={{ border: '1px solid var(--purple)33', background: 'var(--purple-dim)', textAlign: 'center' }}>
                <div style={{ fontSize: 14, color: 'var(--text2)', marginBottom: 12 }}>
                  💡 Add your Claude API key in Settings for AI-powered, personalized suggestions.
                </div>
                <button className="btn btn-sm btn-primary" onClick={() => navigate('/settings')}>Add API Key →</button>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  )
}

function SuggestionCard({ suggestion }) {
  const cat = CATEGORIES.find(c => c.id === suggestion.category)
  return (
    <a href={suggestion.url} target="_blank" rel="noopener noreferrer" style={{ textDecoration: 'none' }}>
      <div className="suggestion-card" style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
        <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
          <div className="suggestion-thumb">{cat?.emoji || '▶️'}</div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontWeight: 600, fontSize: 15, color: 'var(--text)', lineHeight: 1.3, marginBottom: 4 }}>{suggestion.title}</div>
            <div style={{ fontSize: 13, color: 'var(--text2)' }}>{suggestion.creator}</div>
            <div style={{ fontSize: 11, color: 'var(--text3)', marginTop: 2 }}>{suggestion.type === 'channel' ? '📺 Channel' : '🎬 Video'}</div>
          </div>
        </div>
        {suggestion.why && (
          <div style={{ fontSize: 13, color: 'var(--text2)', lineHeight: 1.5 }}>
            💡 {suggestion.why}
          </div>
        )}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          {cat && <span className="chip chip-allow">{cat.emoji} {cat.label}</span>}
          <div style={{ display: 'flex', alignItems: 'center', gap: 4, color: 'var(--purple-light)', fontSize: 13, fontWeight: 600 }}>
            Watch on YouTube ↗
          </div>
        </div>
      </div>
    </a>
  )
}
