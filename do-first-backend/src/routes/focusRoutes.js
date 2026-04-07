const express = require('express');
const router = express.Router();

const authMiddleware = require('../middleware/authMiddleware');

const {
  start,
  active,
  stop,
  history,
  cancel,
  endFocus
} = require('../controllers/focusController');

router.post('/start', authMiddleware, start);
router.get('/active', authMiddleware, active);
router.patch('/stop', authMiddleware, stop);
router.get('/', authMiddleware, history);
router.patch('/:id/cancel', authMiddleware, cancel);

router.post('/end', authMiddleware, endFocus);

module.exports = router;