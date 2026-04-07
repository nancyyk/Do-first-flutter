const router = require("express").Router();
const controller = require("../controllers/taskController");
const authMiddleware = require("../middleware/authMiddleware");

router.use(authMiddleware);

router.post("/", controller.createTask);
router.get("/", controller.getTasks);

router.put("/:id", controller.updateTask);
router.delete("/:id", controller.deleteTask);

router.patch("/:id/complete", controller.completeTask);

module.exports = router;