function calculateUrgency(deadline) {
  const now = new Date();
  const due = new Date(deadline);

  const diffHours = (due - now) / (1000 * 60 * 60);

  if (diffHours <= 24) return 5;
  if (diffHours <= 72) return 4;
  if (diffHours <= 168) return 3;
  if (diffHours <= 336) return 2;

  return 1;
}

function deadlineFactor(deadline) {
  const now = new Date();
  const due = new Date(deadline);

  const diffDays =
    (due - now) / (1000 * 60 * 60 * 24);

  if (diffDays <= 1) return 1.5;
  if (diffDays <= 3) return 1.3;
  if (diffDays <= 7) return 1.15;
  if (diffDays <= 14) return 1.05;

  return 1;
}

function calculateDeadlineScore(deadline) {
  const now = new Date();
  const due = new Date(deadline);

  const diffDays =
    (due - now) / (1000 * 60 * 60 * 24);

  if (diffDays <= 1) return 5;
  if (diffDays <= 3) return 4;
  if (diffDays <= 7) return 3;
  if (diffDays <= 14) return 2;

  return 1;
}

function calculateScore(
  importance,
  urgency,
  difficulty,
  deadline
) {

  const deadlineScore = calculateDeadlineScore(deadline);

  const finalScore =
    (0.3 * importance) +
    (0.3 * urgency) +
    (0.2 * difficulty) +
    (0.2 * deadlineScore);

  return Number(finalScore.toFixed(2));
}

function getPriority(score) {
  if (score >= 3.5) return "HIGH";
  if (score >= 2) return "MEDIUM";
  return "LOW";
}


module.exports = {
  calculateUrgency,
  calculateScore,
  getPriority
};