import { useGoals } from '../contexts/GoalsContext.jsx'

export default function Settings() {
  const { settings, setSettings } = useGoals()

  const update = (key, val) => setSettings(prev => ({ ...prev, [key]: val }))

  return (
    <div>
      <div className="page-header">
        <h2>Settings</h2>
      </div>

      <div style={{ padding: '0 16px', display: 'flex', flexDirection: 'column', gap: 20 }}>
        {/* Install banner */}
        <div className="card" style={{ background: 'linear-gradient(135deg, #7c3aed22, #3b82f622)', border: '1px solid var(--purple)33' }}>
          <div style={{ fontWeight: 700, fontSize: 15, marginBottom: 6 }}>📱 Add to Home Screen</div>
          <div style={{ color: 'var(--text2)', fontSize: 13, lineHeight: 1.6, marginBottom: 12 }}>
            Install FocusFlow on your iPhone for the native app experience:
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {[
              { n: '1', text: 'Tap the Share button (□↑) in Safari' },
              { n: '2', text: 'Scroll down and tap "Add to Home Screen"' },
              { n: '3', text: 'Tap "Add" — FocusFlow icon appears on your home screen!' },
            ].map(s => (
              <div key={s.n} style={{ display: 'flex', gap: 10, alignItems: 'flex-start' }}>
                <div style={{ width: 22, height: 22, borderRadius: 11, background: 'var(--purple)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 11, fontWeight: 700, flexShrink: 0, marginTop: 1 }}>{s.n}</div>
                <div style={{ fontSize: 13, color: 'var(--text2)', lineHeight: 1.5 }}>{s.text}</div>
              </div>
            ))}
          </div>
        </div>

        {/* AI Keys */}
        <div>
          <div style={{ fontWeight: 700, fontSize: 17, marginBottom: 12 }}>🤖 AI Integration</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            <div className="card">
              <div style={{ fontWeight: 600, marginBottom: 4 }}>Claude API Key</div>
              <div style={{ color: 'var(--text2)', fontSize: 12, marginBottom: 10 }}>Powers content analysis and personalized suggestions. Your key is stored only on this device.</div>
              <input
                className="input"
                type="password"
                placeholder="sk-ant-..."
                value={settings.claudeKey || ''}
                onChange={e => update('claudeKey', e.target.value)}
                autoCapitalize="none"
                autoCorrect="off"
              />
              <a href="https://console.anthropic.com" target="_blank" rel="noopener noreferrer" style={{ display: 'block', marginTop: 8, fontSize: 12, color: 'var(--purple-light)', textDecoration: 'none' }}>
                Get your free API key → console.anthropic.com ↗
              </a>
            </div>
          </div>
        </div>

        {/* How it works */}
        <div>
          <div style={{ fontWeight: 700, fontSize: 17, marginBottom: 12 }}>⚡ How FocusFlow Works</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {[
              { icon: '🎯', title: 'Define Your Goals', desc: 'Tell FocusFlow what you want to achieve and what content aligns with those goals.' },
              { icon: '🔮', title: 'Intention Gate', desc: 'Before opening YouTube or Instagram, set your intention. AI checks if it aligns with your goals.' },
              { icon: '⏱️', title: 'Focus Timer', desc: 'Track how long you watch. Awareness of time spent is powerful for behaviour change.' },
              { icon: '✨', title: 'Smart Suggestions', desc: 'Claude AI curates a personalized feed of goal-aligned content from YouTube.' },
              { icon: '📊', title: 'Progress Dashboard', desc: 'See your alignment score, daily streaks, and content breakdown.' },
            ].map(item => (
              <div key={item.title} className="card-sm" style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
                <div style={{ fontSize: 22, flexShrink: 0 }}>{item.icon}</div>
                <div>
                  <div style={{ fontWeight: 600, fontSize: 14 }}>{item.title}</div>
                  <div style={{ color: 'var(--text2)', fontSize: 13, marginTop: 2, lineHeight: 1.5 }}>{item.desc}</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Note on native blocking */}
        <div className="card" style={{ background: 'rgba(251,191,36,0.06)', border: '1px solid rgba(251,191,36,0.2)' }}>
          <div style={{ fontWeight: 600, fontSize: 14, marginBottom: 6 }}>⚠️ About Content Blocking</div>
          <div style={{ color: 'var(--text2)', fontSize: 13, lineHeight: 1.6 }}>
            iOS sandboxing prevents web apps from blocking other apps at the network level. FocusFlow uses the <strong style={{ color: 'var(--text)' }}>Intention Gate</strong> approach — creating a mindful pause before you scroll. Research shows this reduces mindless consumption more effectively than hard blocks, which users often circumvent.
            <br /><br />
            For hard blocking, use <strong style={{ color: 'var(--text)' }}>iOS Screen Time</strong> → App Limits, then use FocusFlow for mindful intention-setting.
          </div>
        </div>

        <div style={{ textAlign: 'center', color: 'var(--text3)', fontSize: 12, paddingBottom: 8 }}>
          FocusFlow v1.0 · Built with Claude AI
        </div>
      </div>
    </div>
  )
}
