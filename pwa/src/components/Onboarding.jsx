import { useState } from 'react'
import { useGoals } from '../contexts/GoalsContext.jsx'
import { GOAL_PRESETS } from '../services/categories.js'

const slides = [
  { icon: '🧠', title: 'Take Back\nYour Attention', body: 'The average person loses 2.5 hours/day to mindless scrolling. FocusFlow turns that time into real progress.', color: '#7c3aed' },
  { icon: '🔮', title: 'Intention\nBefore Scrolling', body: 'Before you open YouTube or Instagram, set your intention. The app creates a mindful pause that stops mindless consumption.', color: '#3b82f6' },
  { icon: '✨', title: 'AI-Curated\nFor Your Goals', body: 'Claude AI analyzes your goals and curates a personalized feed of content that actually helps you grow.', color: '#f97316' },
]

export default function Onboarding({ onComplete }) {
  const [page, setPage] = useState(0)
  const [pickingGoal, setPickingGoal] = useState(false)
  const { addGoal } = useGoals()

  const handleGoalPick = (preset) => {
    addGoal({ ...preset, description: preset.description })
    onComplete()
  }

  if (pickingGoal) return <GoalPicker onPick={handleGoalPick} onSkip={onComplete} />

  const slide = slides[page]
  return (
    <div style={{ height: '100dvh', display: 'flex', flexDirection: 'column', padding: '0 28px', background: 'var(--bg)' }}>
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 32 }}>
        <div style={{ width: 120, height: 120, borderRadius: 36, background: slide.color + '22', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 56 }}>
          {slide.icon}
        </div>
        <div style={{ textAlign: 'center', gap: 12, display: 'flex', flexDirection: 'column' }}>
          <h1 style={{ whiteSpace: 'pre-line', lineHeight: 1.15 }}>{slide.title}</h1>
          <p style={{ color: 'var(--text2)', fontSize: 16, lineHeight: 1.6 }}>{slide.body}</p>
        </div>
        <div style={{ display: 'flex', gap: 6 }}>
          {slides.map((_, i) => (
            <div key={i} className={`onboarding-dot ${i === page ? 'active' : ''}`} />
          ))}
        </div>
      </div>
      <div style={{ paddingBottom: 'calc(env(safe-area-inset-bottom, 34px) + 20px)', gap: 12, display: 'flex', flexDirection: 'column' }}>
        <button className="btn btn-primary btn-full" style={{ fontSize: 17 }} onClick={() => {
          if (page < slides.length - 1) setPage(p => p + 1)
          else setPickingGoal(true)
        }}>
          {page < slides.length - 1 ? 'Continue' : 'Get Started →'}
        </button>
        {page < slides.length - 1 && (
          <button className="btn btn-ghost btn-full" onClick={() => setPickingGoal(true)}>Skip intro</button>
        )}
      </div>
    </div>
  )
}

function GoalPicker({ onPick, onSkip }) {
  return (
    <div style={{ height: '100dvh', display: 'flex', flexDirection: 'column', background: 'var(--bg)' }}>
      <div style={{ padding: 'calc(env(safe-area-inset-top, 44px) + 20px) 20px 12px' }}>
        <h2>Choose Your First Goal</h2>
        <p style={{ color: 'var(--text2)', marginTop: 4, fontSize: 15 }}>You can add more or customize later.</p>
      </div>
      <div style={{ flex: 1, overflowY: 'auto', padding: '8px 20px' }}>
        {GOAL_PRESETS.map((preset, i) => (
          <button key={i} onClick={() => onPick(preset)} style={{
            width: '100%', display: 'flex', alignItems: 'center', gap: 14, padding: '14px 16px',
            background: 'var(--card)', border: '1px solid var(--border)', borderRadius: 16,
            marginBottom: 10, cursor: 'pointer', textAlign: 'left', WebkitTapHighlightColor: 'transparent'
          }}>
            <div style={{ width: 52, height: 52, borderRadius: 14, background: preset.color + '22', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 26, flexShrink: 0 }}>
              {preset.emoji}
            </div>
            <div style={{ flex: 1 }}>
              <div style={{ fontWeight: 600, fontSize: 16, color: 'var(--text)' }}>{preset.title}</div>
              <div style={{ color: 'var(--text2)', fontSize: 13, marginTop: 2 }}>{preset.description}</div>
            </div>
            <div style={{ color: 'var(--text3)', fontSize: 18 }}>›</div>
          </button>
        ))}
      </div>
      <div style={{ padding: '12px 20px', paddingBottom: 'calc(env(safe-area-inset-bottom, 34px) + 12px)' }}>
        <button className="btn btn-ghost btn-full" onClick={onSkip}>I'll set my goal later</button>
      </div>
    </div>
  )
}
