const supabase = require("../config/supabase");
const focusService = require('../services/focusService');

async function start(req, res) {
  try {
    const session =
      await focusService.startFocus(
        req.user.id,
        req.body.task_id
      );

    res.status(201).json(session);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function active(req, res) {
  try {
    const session =
      await focusService.getActiveFocus(req.user.id);
    res.json(session);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

async function stop(req, res) {
  try {
    const session =
      await focusService.stopFocus(req.user.id);
    res.json(session);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function history(req, res) {
  try {
    const data =
      await focusService.getHistory(req.user.id);
    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

async function cancel(req, res) {
  try {
    const session =
      await focusService.cancelFocus(
        req.user.id,
        req.params.id
      );

    res.json(session);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function endFocus(req, res) {
  try {
    const userId = req.user.id;

    const { data: session, error: findError } =
      await supabase
        .from('focus_sessions')
        .select('*')
        .eq('user_id', userId)
        .eq('status', 'active')
        .maybeSingle();

    if (findError) throw findError;
    if (!session)
      return res.status(404).json({
        error: 'No active focus session'
      });

    const endedAt = new Date();

    const duration =
      Math.round(
        (endedAt - new Date(session.started_at)) / 60000
      );

    const { data: updatedSession, error } =
      await supabase
        .from('focus_sessions')
        .update({
          ended_at: endedAt,
          duration_minutes: duration,
          status: 'completed'
        })
        .eq('id', session.id)
        .select()
        .single();

    if (error) throw error;

    await supabase
      .from('tasks')
      .update({
        is_completed: true,
        completed_at: new Date()
      })
      .eq('id', session.task_id)
      .eq('user_id', userId);

    res.json(updatedSession);

  } catch (err) {
    console.error(err);
    res.status(500).json({
      error: 'Failed to end focus session'
    });
  }
}

module.exports = {
  start,
  active,
  stop,
  history,
  cancel,
  endFocus
};