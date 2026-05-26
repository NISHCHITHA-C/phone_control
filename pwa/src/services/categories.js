export const CATEGORIES = [
  // Productive
  { id: 'programming', label: 'Programming', emoji: '💻', productive: true, keywords: ['code','programming','developer','python','swift','javascript','algorithm','github','tutorial','software'] },
  { id: 'technology', label: 'Technology', emoji: '⚙️', productive: true, keywords: ['tech','technology','ai','machine learning','robotics','gadget','innovation','startup'] },
  { id: 'education', label: 'Education', emoji: '🎓', productive: true, keywords: ['education','learn','study','knowledge','lecture','explain','course'] },
  { id: 'science', label: 'Science', emoji: '🔬', productive: true, keywords: ['science','physics','chemistry','biology','experiment','research','space','nasa'] },
  { id: 'business', label: 'Business', emoji: '💼', productive: true, keywords: ['business','entrepreneur','startup','company','strategy','marketing','sales'] },
  { id: 'finance', label: 'Finance', emoji: '💰', productive: true, keywords: ['finance','investing','stocks','crypto','money','wealth','budget','economy'] },
  { id: 'fitness', label: 'Fitness', emoji: '💪', productive: true, keywords: ['workout','exercise','fitness','gym','training','bodybuilding','cardio','yoga'] },
  { id: 'health', label: 'Health', emoji: '❤️', productive: true, keywords: ['health','medical','wellness','doctor','medicine','mental health','nutrition'] },
  { id: 'art', label: 'Art & Design', emoji: '🎨', productive: true, keywords: ['art','design','drawing','painting','creative','illustration','ui','ux'] },
  { id: 'music', label: 'Music', emoji: '🎵', productive: true, keywords: ['music','instrument','piano','guitar','singing','composition','production'] },
  { id: 'selfimprovement', label: 'Self Improvement', emoji: '⭐', productive: true, keywords: ['self improvement','productivity','mindset','habits','motivation','discipline','growth'] },
  { id: 'philosophy', label: 'Philosophy', emoji: '🧠', productive: true, keywords: ['philosophy','stoicism','psychology','consciousness','ethics','wisdom'] },
  { id: 'cooking', label: 'Cooking', emoji: '🍳', productive: true, keywords: ['cooking','recipe','chef','food prep','healthy eating','meal'] },
  { id: 'language', label: 'Languages', emoji: '🌍', productive: true, keywords: ['language','spanish','french','japanese','learn language','fluent','vocabulary'] },
  { id: 'history', label: 'History', emoji: '📜', productive: true, keywords: ['history','historical','ancient','war','civilization','documentary','biography'] },

  // Distracting
  { id: 'gaming', label: 'Gaming', emoji: '🎮', productive: false, keywords: ['gaming','game','gamer','esports','playstation','xbox','nintendo','twitch','lets play','walkthrough'] },
  { id: 'entertainment', label: 'Entertainment', emoji: '🎭', productive: false, keywords: ['entertainment','movie review','series','show','celebrity','hollywood','trailer'] },
  { id: 'gossip', label: 'Gossip & Drama', emoji: '💬', productive: false, keywords: ['drama','gossip','beef','tea','exposed','caught','cheating','fight','roast','cancelled'] },
  { id: 'memes', label: 'Memes', emoji: '😂', productive: false, keywords: ['meme','funny','lol','trending','viral','hilarious','compilation','fails','moments'] },
  { id: 'celebrity', label: 'Celebrity', emoji: '⭐', productive: false, keywords: ['celebrity','kardashian','influencer','famous','paparazzi','red carpet'] },
  { id: 'beauty', label: 'Beauty', emoji: '💄', productive: false, keywords: ['makeup','beauty','skincare','haul','grwm','get ready with me','sephora'] },
  { id: 'prank', label: 'Pranks', emoji: '🎭', productive: false, keywords: ['prank','challenge','dare','reaction','surprised','gone wrong'] },
]

export const getCategory = (id) => CATEGORIES.find(c => c.id === id)

export const detectCategory = (text) => {
  const lower = text.toLowerCase()
  let best = null, bestCount = 0
  for (const cat of CATEGORIES) {
    const count = cat.keywords.filter(k => lower.includes(k)).length
    if (count > bestCount) { best = cat; bestCount = count }
  }
  return best
}

export const GOAL_PRESETS = [
  { title: 'Tech & Programming', emoji: '💻', color: '#3b82f6', description: 'Learn to code and build software', targetCategories: ['programming','technology','education'], blockedCategories: ['gaming','entertainment','gossip','memes'], dailyMinutes: 60 },
  { title: 'Health & Fitness', emoji: '💪', color: '#10b981', description: 'Build a healthier body and mind', targetCategories: ['fitness','health','selfimprovement'], blockedCategories: ['gaming','gossip','entertainment','memes'], dailyMinutes: 45 },
  { title: 'Business & Finance', emoji: '📈', color: '#7c3aed', description: 'Build wealth and entrepreneurial skills', targetCategories: ['business','finance','selfimprovement'], blockedCategories: ['gaming','entertainment','gossip','celebrity'], dailyMinutes: 60 },
  { title: 'Creative Arts', emoji: '🎨', color: '#f97316', description: 'Develop art, design, and music skills', targetCategories: ['art','music','education'], blockedCategories: ['gossip','celebrity','prank'], dailyMinutes: 90 },
  { title: 'Science & Learning', emoji: '🔬', color: '#06b6d4', description: 'Explore science, history, and ideas', targetCategories: ['science','history','philosophy','education'], blockedCategories: ['gaming','entertainment','gossip'], dailyMinutes: 60 },
]
