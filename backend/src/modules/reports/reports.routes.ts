import { Router } from "express";
import { AuthenticatedRequest } from "../../middleware/auth.js";
import { prisma } from "../../utils/prisma.js";

const getDateRange = (period: "daily" | "weekly" | "monthly"): Date => {
  const now = new Date();
  const start = new Date(now);
  start.setHours(0, 0, 0, 0);

  if (period === "weekly") {
    start.setDate(now.getDate() - 6);
  } else if (period === "monthly") {
    start.setDate(now.getDate() - 29);
  }

  return start;
};

export const reportsRouter = Router();

reportsRouter.get("/:period", async (req: AuthenticatedRequest, res) => {
  const period = req.params.period;
  if (!["daily", "weekly", "monthly"].includes(period)) {
    res.status(400).json({ error: "Invalid period" });
    return;
  }

  const start = getDateRange(period as "daily" | "weekly" | "monthly");
  const activities = await prisma.activity.findMany({
    where: {
      userId: req.userId,
      date: { gte: start },
    },
  });

  const totalMinutes = activities.reduce((sum, item) => sum + item.durationMin, 0);
  const byCategory = activities.reduce<Record<string, number>>((acc, item) => {
    const key = item.categoryId ?? "uncategorized";
    acc[key] = (acc[key] ?? 0) + item.durationMin;
    return acc;
  }, {});

  res.json({
    period,
    startDate: start.toISOString(),
    totalEntries: activities.length,
    totalMinutes,
    byCategory,
  });
});
