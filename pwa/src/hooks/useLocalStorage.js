import { useState } from 'react'

export function useLocalStorage(key, initialValue) {
  const [stored, setStored] = useState(() => {
    try {
      const item = window.localStorage.getItem(key)
      return item ? JSON.parse(item) : initialValue
    } catch {
      return initialValue
    }
  })

  const setValue = (value) => {
    setStored(prev => {
      const next = typeof value === 'function' ? value(prev) : value
      try { window.localStorage.setItem(key, JSON.stringify(next)) } catch {}
      return next
    })
  }

  return [stored, setValue]
}
