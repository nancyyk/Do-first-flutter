const supabase = require('../config/supabase');

async function startFocus(userId, taskId) {

  if (!taskId)
    throw new Error('task_id wajib');

  const { data: active, error } = await supabase
    .from('focus_sessions')
    .select('*')
    .eq('user_id', userId)
    .eq('status', 'active');

  if (error) throw error;

  if (active && active.length > 0)
    throw new Error('Masih ada focus aktif');

  const { data, error: insertError } = await supabase
    .from('focus_sessions')
    .insert([
      {
        user_id: userId,
        task_id: taskId,
        status: 'active'
      }
    ])
    .select()
    .single();

  if (insertError) throw insertError;

  return data;
}

async function getActiveFocus(userId) {

  const { data, error } = await supabase
    .from('focus_sessions')
    .select('*')
    .eq('user_id', userId)
    .eq('status', 'active')
    .maybeSingle(); // 🔥 FIX

  if (error) throw error;

  return data;
}

async function stopFocus(userId) {

  const { data: session, error } = await supabase
    .from('focus_sessions')
    .select('*')
    .eq('user_id', userId)
    .eq('status', 'active')
    .maybeSingle(); // 🔥 FIX

  if (error) throw error;

  if (!session)
    throw new Error('Tidak ada focus aktif');

  const started = new Date(session.started_at);
  const now = new Date();

  const duration =
    Math.floor((now - started) / 60000);

  const { data, error: updateError } = await supabase
    .from('focus_sessions')
    .update({
      ended_at: now,
      duration_minutes: duration,
      status: 'completed'
    })
    .eq('id', session.id)
    .select()
    .single();

  if (updateError) throw updateError;

  return data;
}

async function getHistory(userId) {

  const { data, error } = await supabase
    .from('focus_sessions')
    .select('*')
    .eq('user_id', userId)
    .order('created_at', { ascending: false });

  if (error) throw error;

  return data;
}

async function cancelFocus(userId, sessionId) {

  const { data, error } = await supabase
    .from('focus_sessions')
    .update({
      status: 'cancelled',
      ended_at: new Date()
    })
    .eq('id', sessionId)
    .eq('user_id', userId)
    .select()
    .single();

  if (error) throw error;

  return data;
}

module.exports = {
  startFocus,
  getActiveFocus,
  stopFocus,
  getHistory,
  cancelFocus
};