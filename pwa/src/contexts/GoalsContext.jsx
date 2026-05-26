import { createContext, useContext } from 'react'
export const GoalsContext = createContext(null)
export const useGoals = () => useContext(GoalsContext)
