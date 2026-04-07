const dashboardService =
  require('../services/dashboardService');

async function dashboard(req, res) {
  try {

    const data =
      await dashboardService.getDashboard(
        req.user.id
      );

    res.json(data);

  } catch (err) {
    console.error(err);
    res.status(500).json({
      error: err.message
    });
  }
}

module.exports = { dashboard };