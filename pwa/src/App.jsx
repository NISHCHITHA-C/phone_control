import { useState, useEffect } from 'react'
import { Routes, Route, useNavigate, useLocation } from 'react-router-dom'
import Dashboard from './components/Dashboard.jsx'
import Goals from './components/Goals.jsx'
import Suggestions from './components/Suggestions.jsx'
import FocusMode from './components/FocusMode.jsx'
import Settings from './components/Settings.jsx'
import Onboarding from './components/Onboarding.jsx'
import TabBar from './components/TabBar.jsx'
import { GoalsContext } from './contexts/GoalsContext.jsx'
import { useLocalStorage } from './hooks/useLocalStorage.js'

export default function App() {
  const [onboarded, setOnboarded] = useLocalStorage('ff_onboarded', false)
  const [goals, setGoals] = useLocalStorage('ff_goals', [])
  const [sessions, setSessions] = useLocalStorage('ff_sessions', [])
  const [settings, setSettings] = useLocalStorage('ff_settings', { claudeKey: '', ytKey: '', notifs: true })
  const location = useLocation()
  const navigate = useNavigate()

  const activeGoal = goals.find(g => g.isActive) || goals[0] || null

  const addGoal = (goal) => {
    const newGoal = { ...goal, id: Date.now().toString(), createdAt: Date.now(), isActive: goals.length === 0 }
    setGoals(prev => [...prev, newGoal])
  }

  const updateGoal = (updated) => setGoals(prev => prev.map(g => g.id === updated.id ? updated : g))
  const deleteGoal = (id) => setGoals(prev => prev.filter(g => g.id !== id))
  const setActive = (id) => setGoals(prev => prev.map(g => ({ ...g, isActive: g.id === id })))

  const addSession = (session) => {
    setSessions(prev => [{ ...session, id: Date.now().toString(), ts: Date.now() }, ...prev].slice(0, 200))
  }

  if (!onboarded) {
    return (
      <GoalsContext.Provider value={{ goals, activeGoal, addGoal, updateGoal, deleteGoal, setActive, sessions, addSession, settings, setSettings }}>
        <Onboarding onComplete={() => setOnboarded(true)} />
      </GoalsContext.Provider>
    )
  }

  const tabs = [
    { path: '/', label: 'Dashboard', icon: '📊' },
    { path: '/goals', label: 'Goals', icon: '🎯' },
    { path: '/focus', label: 'Focus', icon: '🔮' },
    { path: '/suggest', label: 'For You', icon: '✨' },
    { path: '/settings', label: 'Settings', icon: '⚙️' },
  ]

  return (
    <GoalsContext.Provider value={{ goals, activeGoal, addGoal, updateGoal, deleteGoal, setActive, sessions, addSession, settings, setSettings }}>
      <div style={{ display: 'flex', flexDirection: 'column', height: '100dvh', overflow: 'hidden' }}>
        <div className="screen screen-top" style={{ flex: 1 }}>
          <Routes>
            <Route path="/" element={<Dashboard />} />
            <Route path="/goals" element={<Goals />} />
            <Route path="/focus" element={<FocusMode />} />
            <Route path="/suggest" element={<Suggestions />} />
            <Route path="/settings" element={<Settings />} />
          </Routes>
        </div>
        <TabBar tabs={tabs} current={location.pathname} onNav={navigate} />
      </div>
    </GoalsContext.Provider>
  )
}
