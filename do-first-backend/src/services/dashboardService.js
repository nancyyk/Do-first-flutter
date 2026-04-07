const supabase = require('../config/supabase');

async function getDashboard(userId) {

  const today = new Date().toISOString().split('T')[0];

  const { data: focusToday } = await supabase
    .from('focus_sessions')
    .select('duration_minutes')
    .eq('user_id', userId)
    .eq('status', 'completed')
    .gte('created_at', today);

  const totalFocusMinutes =
    focusToday.reduce(
      (sum, f) => sum + (f.duration_minutes || 0),
      0
    );

  const { count: totalTasks } = await supabase
    .from('tasks')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', userId);

  const { count: completedTasks } = await supabase
    .from('tasks')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', userId)
    .eq('is_completed', true);

  const { count: todayTasks } = await supabase
    .from('tasks')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', userId)
    .gte('created_at', today);

  const { count: todayCompleted } = await supabase
    .from('tasks')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', userId)
    .eq('is_completed', true)
    .gte('created_at', today);

  const { data: highestPriority } = await supabase
    .from('tasks')
    .select('*')
    .eq('user_id', userId)
    .eq('is_completed', false)
    .order('score', { ascending: false })
    .limit(1)
    .single();

  const { data: upNext } = await supabase
    .from('tasks')
    .select('*')
    .eq('user_id', userId)
    .eq('is_completed', false)
    .order('deadline', { ascending: true })
    .limit(1)
    .single();

  const productivityScore =
    totalTasks === 0
      ? 0
      : Math.round(
          (completedTasks / totalTasks) * 100
        );

  return {

    focus_today_minutes: totalFocusMinutes,

    tasks: {
      total: totalTasks,
      completed: completedTasks
    },

    daily_progress: {
      completed_today: todayCompleted,
      total_today: todayTasks
    },

    highest_priority: highestPriority || null,

    up_next: upNext || null,

    productivity_score: productivityScore
  };
}

module.exports = { getDashboard };