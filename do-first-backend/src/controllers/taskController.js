const taskService = require("../services/taskService");

async function createTask(req, res) {
  try {
    const task = await taskService.createTask(req.user.id, req.body);
    res.status(201).json(task);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

async function getTasks(req, res) {
  try {
    const tasks = await taskService.getAllTasks(req.user.id, req.query);
    res.json(tasks);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

async function updateTask(req, res) {
  try {
    const task = await taskService.updateTask(
      req.user.id,
      req.params.id,
      req.body
    );
    res.json(task);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

async function deleteTask(req, res) {
  try {
    await taskService.deleteTask(req.user.id, req.params.id);
    res.json({ message: "Task deleted" });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

async function completeTask(req, res) {
  try {
    const task = await taskService.completeTask(
      req.user.id,
      req.params.id
    );
    res.json(task);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
}

module.exports = {
  createTask,
  getTasks,
  updateTask,
  deleteTask,
  completeTask
};