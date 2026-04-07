// services/taskService.js

const supabase = require("../config/supabase");
const {
  calculateUrgency,
  calculateScore,
  getPriority
} = require("./scoringService");


async function createTask(userId, payload) {

  const urgency =
    payload.urgency ?? calculateUrgency(payload.deadline);

  const score = calculateScore(
    payload.importance,
    urgency,
    payload.difficulty,
    payload.deadline
  );

  const { data, error } = await supabase
    .from("tasks")
    .insert([{
      user_id: userId,
      title: payload.title,
      category: payload.category || "General",
      deadline: payload.deadline,
      importance: payload.importance,
      difficulty: payload.difficulty,
      urgency,
      score,
      is_completed: false
    }])
    .select()
    .single();

  if (error) throw error;

  return formatTask(data);
}


async function getAllTasks(userId, query) {

  let q = supabase
    .from("tasks")
    .select()
    .eq("user_id", userId);

  if (query.completed) {
    q = q.eq(
      "is_completed",
      query.completed === "true"
    );
  }

  const { data, error } =
    await q.order("score", { ascending: false });

  if (error) throw error;

  return data.map(formatTask);
}

async function updateTask(userId, taskId, payload) {

  const urgency =
    payload.urgency ?? calculateUrgency(payload.deadline);

  const score = calculateScore(
    payload.importance,
    urgency,
    payload.difficulty,
    payload.deadline
  );

  const { data, error } = await supabase
    .from("tasks")
    .update({
      title: payload.title,
      deadline: payload.deadline,
      importance: payload.importance,
      difficulty: payload.difficulty,
      urgency,
      score
    })
    .eq("id", taskId)
    .eq("user_id", userId)
    .select()
    .single();

  if (error) throw error;

  return formatTask(data);
}


async function completeTask(userId, taskId) {

  const { data, error } = await supabase
    .from("tasks")
    .update({
      is_completed: true,
      completed_at: new Date()
    })
    .eq("id", taskId)
    .eq("user_id", userId)
    .select()
    .single();

  if (error) throw error;

  return formatTask(data);
}


async function deleteTask(userId, taskId) {

  const { error } = await supabase
    .from("tasks")
    .delete()
    .eq("id", taskId)
    .eq("user_id", userId);

  if (error) throw error;
}

function formatTask(task) {
  return {
    id: task.id,
    title: task.title,
    category: task.category,
    deadline: task.deadline,
    importance: task.importance,
    difficulty: task.difficulty,
    urgency: task.urgency,
    score: task.score,
    priority: getPriority(task.score),
    isDone: task.is_completed,
    created_at: task.created_at
  };
}

module.exports = {
  createTask,
  getAllTasks,
  updateTask,
  deleteTask,
  completeTask
};