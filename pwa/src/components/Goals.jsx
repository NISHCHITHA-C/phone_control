import { useState } from 'react'
import { useGoals } from '../contexts/GoalsContext.jsx'
import { CATEGORIES, GOAL_PRESETS } from '../services/categories.js'

export default function Goals() {
  const { goals, activeGoal, addGoal, updateGoal, deleteGoal, setActive } = useGoals()
  const [showAdd, setShowAdd] = useState(false)
  const [editGoal, setEditGoal] = useState(null)

  return (
    <div>
      <div className="page-header">
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <h2>My Goals</h2>
          <button className="btn btn-sm btn-primary" onClick={() => { setEditGoal(null); setShowAdd(true) }}>＋ Add</button>
        </div>
      </div>

      <div style={{ padding: '0 16px', display: 'flex', flexDirection: 'column', gap: 12 }}>
        {goals.length === 0 ? <EmptyState onPreset={addGoal} onCustom={() => setShowAdd(true)} /> : (
          <>
            {goals.map(g => (
              <GoalCard key={g.id} goal={g} isActive={g.id === activeGoal?.id}
                onActivate={() => setActive(g.id)}
                onEdit={() => { setEditGoal(g); setShowAdd(true) }}
                onDelete={() => deleteGoal(g.id)}
              />
            ))}
            <button className="btn btn-secondary btn-full" style={{ marginTop: 4 }} onClick={() => { setEditGoal(null); setShowAdd(true) }}>
              ＋ Add Another Goal
            </button>
          </>
        )}
      </div>

      {showAdd && (
        <AddGoalSheet
          goal={editGoal}
          onSave={(g) => { editGoal ? updateGoal({ ...editGoal, ...g }) : addGoal(g); setShowAdd(false) }}
          onClose={() => setShowAdd(false)}
        />
      )}
    </div>
  )
}

function GoalCard({ goal, isActive, onActivate, onEdit, onDelete }) {
  const [menuOpen, setMenuOpen] = useState(false)
  return (
    <div className="card" style={{ border: isActive ? `2px solid ${goal.color}88` : '1px solid var(--border)' }}>
      <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
        <div style={{ width: 48, height: 48, borderRadius: 14, background: goal.color + '22', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 24, flexShrink: 0 }}>
          {goal.emoji}
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <div style={{ fontWeight: 700, fontSize: 16 }}>{goal.title}</div>
            {isActive && <span className="chip chip-active" style={{ fontSize: 10 }}>ACTIVE</span>}
          </div>
          <div style={{ color: 'var(--text2)', fontSize: 13, marginTop: 2 }}>{goal.description}</div>
        </div>
        <div style={{ position: 'relative' }}>
          <button onClick={() => setMenuOpen(o => !o)} style={{ background: 'none', border: 'none', color: 'var(--text2)', fontSize: 20, cursor: 'pointer', padding: '4px 8px' }}>•••</button>
          {menuOpen && (
            <div style={{ position: 'absolute', right: 0, top: '100%', background: 'var(--bg2)', border: '1px solid var(--border)', borderRadius: 12, zIndex: 50, minWidth: 140, overflow: 'hidden' }} onClick={() => setMenuOpen(false)}>
              {!isActive && <MenuItem onClick={onActivate}>✓ Set Active</MenuItem>}
              <MenuItem onClick={onEdit}>✏️ Edit</MenuItem>
              <MenuItem onClick={onDelete} danger>🗑️ Delete</MenuItem>
            </div>
          )}
        </div>
      </div>

      <div style={{ marginTop: 14, display: 'flex', gap: 12 }}>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 10, color: 'var(--text2)', fontWeight: 600, marginBottom: 6, textTransform: 'uppercase' }}>Targets</div>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4 }}>
            {(goal.targetCategories || []).slice(0, 4).map(id => {
              const cat = CATEGORIES.find(c => c.id === id)
              return cat ? <span key={id} className="chip chip-allow">{cat.emoji} {cat.label}</span> : null
            })}
          </div>
        </div>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 10, color: 'var(--text2)', fontWeight: 600, marginBottom: 6, textTransform: 'uppercase' }}>Blocks</div>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4 }}>
            {(goal.blockedCategories || []).slice(0, 3).map(id => {
              const cat = CATEGORIES.find(c => c.id === id)
              return cat ? <span key={id} className="chip chip-block">{cat.emoji} {cat.label}</span> : null
            })}
          </div>
        </div>
      </div>

      <div style={{ marginTop: 12, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <div style={{ fontSize: 12, color: 'var(--text2)' }}>⏱ {goal.dailyMinutes || 60} min/day target</div>
        {!isActive && (
          <button className="btn btn-sm" style={{ background: goal.color + '22', color: goal.color, border: 'none', cursor: 'pointer' }} onClick={onActivate}>
            Activate
          </button>
        )}
      </div>
    </div>
  )
}

function MenuItem({ children, onClick, danger }) {
  return (
    <div onClick={onClick} style={{
      padding: '12px 16px', cursor: 'pointer', fontSize: 14, color: danger ? 'var(--red)' : 'var(--text)',
      borderBottom: '1px solid var(--border)'
    }}>{children}</div>
  )
}

function EmptyState({ onPreset, onCustom }) {
  return (
    <div>
      <div style={{ textAlign: 'center', padding: '24px 0 20px', color: 'var(--text2)', fontSize: 14 }}>
        <div style={{ fontSize: 48, marginBottom: 12 }}>🎯</div>
        <div style={{ fontWeight: 700, fontSize: 18, color: 'var(--text)', marginBottom: 6 }}>Set Your Goals</div>
        Define what you want to achieve — FocusFlow will help you stay on track.
      </div>
      <div style={{ fontWeight: 600, marginBottom: 10, fontSize: 15 }}>Quick start presets</div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
        {GOAL_PRESETS.map((p, i) => (
          <button key={i} onClick={() => onPreset(p)} style={{
            display: 'flex', alignItems: 'center', gap: 12, padding: 14,
            background: 'var(--card)', border: '1px solid var(--border)', borderRadius: 14,
            cursor: 'pointer', textAlign: 'left', WebkitTapHighlightColor: 'transparent'
          }}>
            <div style={{ width: 44, height: 44, borderRadius: 12, background: p.color + '22', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 22, flexShrink: 0 }}>{p.emoji}</div>
            <div style={{ flex: 1 }}>
              <div style={{ fontWeight: 600, color: 'var(--text)' }}>{p.title}</div>
              <div style={{ fontSize: 12, color: 'var(--text2)' }}>{p.description}</div>
            </div>
            <div style={{ color: 'var(--text3)' }}>›</div>
          </button>
        ))}
      </div>
      <button className="btn btn-secondary btn-full" style={{ marginTop: 12 }} onClick={onCustom}>
        Create Custom Goal
      </button>
    </div>
  )
}

function AddGoalSheet({ goal, onSave, onClose }) {
  const [step, setStep] = useState(0)
  const [title, setTitle] = useState(goal?.title || '')
  const [desc, setDesc] = useState(goal?.description || '')
  const [emoji, setEmoji] = useState(goal?.emoji || '🎯')
  const [color, setColor] = useState(goal?.color || '#7c3aed')
  const [targets, setTargets] = useState(new Set(goal?.targetCategories || []))
  const [blocks, setBlocks] = useState(new Set(goal?.blockedCategories || []))
  const [dailyMins, setDailyMins] = useState(goal?.dailyMinutes || 60)

  const steps = ['Basics', 'Target', 'Block', 'Limit']
  const colors = ['#7c3aed','#3b82f6','#10b981','#f97316','#ef4444','#ec4899','#06b6d4']
  const emojis = ['🎯','💻','💪','📈','🎨','🔬','📚','🎵','🍳','🌍','💼','🧘','🚀','⭐','❤️','🧠']
  const productive = CATEGORIES.filter(c => c.productive)
  const distracting = CATEGORIES.filter(c => !c.productive)

  const toggle = (set, setFn, id) => {
    setFn(prev => { const n = new Set(prev); n.has(id) ? n.delete(id) : n.add(id); return n })
  }

  const save = () => {
    onSave({ title, description: desc, emoji, color, targetCategories: [...targets], blockedCategories: [...blocks], dailyMinutes: dailyMins })
  }

  return (
    <div className="overlay" onClick={onClose}>
      <div className="sheet" onClick={e => e.stopPropagation()}>
        <div className="sheet-handle" />

        {/* Step indicator */}
        <div style={{ display: 'flex', alignItems: 'center', marginBottom: 20 }}>
          {steps.map((s, i) => (
            <div key={i} style={{ display: 'flex', alignItems: 'center', flex: i < steps.length - 1 ? 1 : 'none' }}>
              <div style={{ width: 28, height: 28, borderRadius: 14, background: i <= step ? 'var(--purple)' : 'var(--bg3)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 12, fontWeight: 600, flexShrink: 0, color: i <= step ? '#fff' : 'var(--text2)' }}>
                {i < step ? '✓' : i + 1}
              </div>
              {i < steps.length - 1 && <div style={{ flex: 1, height: 2, background: i < step ? 'var(--purple)' : 'var(--bg3)', margin: '0 4px' }} />}
            </div>
          ))}
        </div>

        {/* Step content */}
        {step === 0 && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <h3>What's your goal?</h3>
            <div style={{ display: 'flex', gap: 12 }}>
              <select value={emoji} onChange={e => setEmoji(e.target.value)} style={{ background: 'var(--bg3)', border: '1px solid var(--border)', borderRadius: 12, padding: '8px', fontSize: 28, color: 'var(--text)', cursor: 'pointer', flexShrink: 0 }}>
                {emojis.map(e => <option key={e} value={e}>{e}</option>)}
              </select>
              <input className="input" placeholder="Goal title (e.g. Learn Swift)" value={title} onChange={e => setTitle(e.target.value)} />
            </div>
            <textarea className="input" style={{ resize: 'none', height: 70, fontFamily: 'inherit' }} placeholder="Short description..." value={desc} onChange={e => setDesc(e.target.value)} />
            <div>
              <div style={{ fontWeight: 600, fontSize: 13, marginBottom: 8 }}>Color</div>
              <div style={{ display: 'flex', gap: 10 }}>
                {colors.map(c => (
                  <div key={c} onClick={() => setColor(c)} style={{ width: 30, height: 30, borderRadius: 15, background: c, cursor: 'pointer', border: color === c ? '3px solid #fff' : '3px solid transparent', boxSizing: 'border-box' }} />
                ))}
              </div>
            </div>
          </div>
        )}

        {step === 1 && (
          <div>
            <h3 style={{ marginBottom: 4 }}>What to target?</h3>
            <div style={{ color: 'var(--text2)', fontSize: 13, marginBottom: 14 }}>Content in these categories will be encouraged.</div>
            <div className="cat-grid">
              {productive.map(cat => (
                <button key={cat.id} className={`cat-btn ${targets.has(cat.id) ? 'selected-allow' : ''}`} onClick={() => toggle(targets, setTargets, cat.id)}>
                  {cat.emoji} <span className="truncate">{cat.label}</span>
                  {targets.has(cat.id) && <span style={{ marginLeft: 'auto', fontSize: 14 }}>✓</span>}
                </button>
              ))}
            </div>
          </div>
        )}

        {step === 2 && (
          <div>
            <h3 style={{ marginBottom: 4 }}>What to block?</h3>
            <div style={{ color: 'var(--text2)', fontSize: 13, marginBottom: 14 }}>We'll flag content in these categories as off-track.</div>
            <div className="cat-grid">
              {distracting.map(cat => (
                <button key={cat.id} className={`cat-btn ${blocks.has(cat.id) ? 'selected-block' : ''}`} onClick={() => toggle(blocks, setBlocks, cat.id)}>
                  {cat.emoji} <span className="truncate">{cat.label}</span>
                  {blocks.has(cat.id) && <span style={{ marginLeft: 'auto', fontSize: 14 }}>✓</span>}
                </button>
              ))}
            </div>
          </div>
        )}

        {step === 3 && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
            <h3>Daily viewing target</h3>
            <div style={{ textAlign: 'center', padding: '20px 0' }}>
              <div style={{ fontSize: 56, fontWeight: 700, color: 'var(--purple-light)' }}>{dailyMins}m</div>
              <div style={{ color: 'var(--text2)', fontSize: 14 }}>per day</div>
            </div>
            <input type="range" min="15" max="180" step="15" value={dailyMins} onChange={e => setDailyMins(+e.target.value)}
              style={{ width: '100%', accentColor: 'var(--purple)' }} />
            <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text3)', fontSize: 12 }}>
              <span>15 min</span><span>3 hours</span>
            </div>
          </div>
        )}

        {/* Navigation */}
        <div style={{ display: 'flex', gap: 10, marginTop: 24, marginBottom: 8 }}>
          {step > 0 && <button className="btn btn-secondary" style={{ flex: 1 }} onClick={() => setStep(s => s - 1)}>← Back</button>}
          <button className="btn btn-primary" style={{ flex: 2 }} onClick={() => step < 3 ? setStep(s => s + 1) : save()} disabled={step === 0 && !title.trim()}>
            {step < 3 ? 'Continue →' : (goal ? '✓ Save Goal' : '✓ Create Goal')}
          </button>
        </div>
      </div>
    </div>
  )
}
