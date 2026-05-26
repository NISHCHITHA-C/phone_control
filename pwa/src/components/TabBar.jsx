export default function TabBar({ tabs, current, onNav }) {
  return (
    <nav className="tab-bar">
      {tabs.map(tab => {
        const active = current === tab.path || (tab.path !== '/' && current.startsWith(tab.path))
        return (
          <div key={tab.path} className={`tab-item ${active ? 'active' : ''}`} onClick={() => onNav(tab.path)}>
            <span className="tab-icon">{tab.icon}</span>
            <span className="tab-label" style={{ color: active ? 'var(--purple-light)' : '' }}>{tab.label}</span>
          </div>
        )
      })}
    </nav>
  )
}
