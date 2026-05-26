export async function getSuggestions(goal, apiKey) {
  if (!apiKey) return getFallbackSuggestions(goal)

  const prompt = `You are a content recommendation assistant. The user has this goal:

Goal: ${goal.title}
Description: ${goal.description}
Target categories: ${goal.targetCategories.join(', ')}

Generate 6 specific YouTube content recommendations that will directly help achieve this goal.
Return ONLY a JSON array with no explanation:
[
  {
    "title": "specific video or channel name",
    "creator": "channel name",
    "why": "one sentence: how this helps the goal",
    "category": "one of the target categories",
    "query": "exact YouTube search query to find this",
    "type": "video or channel or playlist"
  }
]`

  try {
    const res = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
        'anthropic-dangerous-direct-browser-access': 'true'
      },
      body: JSON.stringify({
        model: 'claude-sonnet-4-6',
        max_tokens: 1024,
        messages: [{ role: 'user', content: prompt }]
      })
    })

    const data = await res.json()
    const text = data.content?.[0]?.text || ''
    const jsonMatch = text.match(/\[[\s\S]*\]/)
    if (!jsonMatch) return getFallbackSuggestions(goal)
    const items = JSON.parse(jsonMatch[0])
    return items.map(item => ({
      ...item,
      url: `https://www.youtube.com/results?search_query=${encodeURIComponent(item.query || item.title)}`,
      id: Math.random().toString(36).slice(2)
    }))
  } catch {
    return getFallbackSuggestions(goal)
  }
}

export async function analyzeIntention(text, goal, apiKey) {
  if (!apiKey) return analyzeLocally(text, goal)

  const prompt = `The user wants to watch: "${text}"
Their active goal is: ${goal.title} (${goal.description})
Blocked categories: ${goal.blockedCategories.join(', ')}
Target categories: ${goal.targetCategories.join(', ')}

Is this content aligned with their goal? Reply with JSON only:
{"aligned": true/false, "reason": "one sentence explanation", "suggestion": "what to watch instead if not aligned (optional)"}`

  try {
    const res = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
        'anthropic-dangerous-direct-browser-access': 'true'
      },
      body: JSON.stringify({
        model: 'claude-haiku-4-5-20251001',
        max_tokens: 256,
        messages: [{ role: 'user', content: prompt }]
      })
    })
    const data = await res.json()
    const text2 = data.content?.[0]?.text || '{}'
    const jsonMatch = text2.match(/\{[\s\S]*\}/)
    return jsonMatch ? JSON.parse(jsonMatch[0]) : analyzeLocally(text, goal)
  } catch {
    return analyzeLocally(text, goal)
  }
}

function analyzeLocally(text, goal) {
  const lower = text.toLowerCase()
  const { CATEGORIES, getCategory } = require('./categories.js')

  const blocked = goal.blockedCategories || []
  const targets = goal.targetCategories || []

  for (const catId of blocked) {
    const cat = CATEGORIES.find(c => c.id === catId)
    if (cat?.keywords.some(k => lower.includes(k))) {
      return { aligned: false, reason: `This looks like ${cat.label} content, which is blocked for your ${goal.title} goal.` }
    }
  }
  for (const catId of targets) {
    const cat = CATEGORIES.find(c => c.id === catId)
    if (cat?.keywords.some(k => lower.includes(k))) {
      return { aligned: true, reason: `This aligns with your ${goal.title} goal!` }
    }
  }
  return { aligned: true, reason: 'Content seems neutral — proceed mindfully.' }
}

function getFallbackSuggestions(goal) {
  const searchMap = {
    'programming': ['Traversy Media web dev tutorial', 'The Coding Train projects', 'CS50 Harvard intro programming'],
    'technology': ['Fireship tech explained', 'Two Minute Papers AI research', 'Mark Rober engineering'],
    'education': ['Kurzgesagt explained', 'TED-Ed lessons', 'CrashCourse subjects'],
    'science': ['Veritasium science', 'SciShow explained', 'PBS Space Time physics'],
    'business': ['YCombinator startup school', 'How I Built This podcast', 'Alex Hormozi business advice'],
    'finance': ['Graham Stephan investing', 'Andrei Jikh finance basics', 'The Plain Bagel ETFs'],
    'fitness': ['Jeff Nippard science-based training', 'AthleanX workouts', 'Doctor Mike health'],
    'health': ['HealthLine nutrition', 'Doctor Mike explained', 'Huberman Lab science'],
    'art': ['Proko figure drawing', 'The Futur design business', 'Adobe Creative Cloud tutorials'],
    'music': ['Adam Neely music theory', 'Rick Beato everything music', 'Signals Music production'],
    'selfimprovement': ['Ali Abdaal productivity', 'Matt D\'Avella minimalism', 'Andrew Huberman habits'],
    'philosophy': ['Philosophize This podcast', 'Einzelgänger stoicism', 'Academy of Ideas philosophy'],
  }

  const suggestions = []
  for (const catId of (goal.targetCategories || []).slice(0, 3)) {
    const items = searchMap[catId] || [`${catId} tutorial for beginners`]
    for (const q of items.slice(0, 2)) {
      suggestions.push({
        id: Math.random().toString(36).slice(2),
        title: q,
        creator: 'YouTube',
        why: `Relevant to your ${goal.title} goal`,
        category: catId,
        query: q,
        url: `https://www.youtube.com/results?search_query=${encodeURIComponent(q)}`,
        type: 'search'
      })
    }
  }
  return suggestions
}
