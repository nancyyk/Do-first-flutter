require('dotenv').config();

const express = require('express');
const cors = require('cors');

const app = express();

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
  res.send('🚀 Do First Backend Running');
});


// Public Routes 
const authRoutes = require('./routes/authRoutes');
app.use('/api/v1/auth', authRoutes);

// Protected Routes
const taskRoutes = require('./routes/taskRoutes');
const focusRoutes = require('./routes/focusRoutes');
const dashboardRoutes = require('./routes/dashboardRoutes');

app.use('/api/v1/tasks', taskRoutes);
app.use('/api/v1/focus', focusRoutes);
app.use('/api/v1/dashboard', dashboardRoutes);


app.use((req, res) => {
  res.status(404).json({
    error: 'Route not found'
  });
});

app.use((err, req, res, next) => {
  console.error(err);

  res.status(500).json({
    error: 'Internal Server Error'
  });
});

module.exports = app;