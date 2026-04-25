import { Response, Router } from "express";
import { z } from "zod";
import { AuthenticatedRequest } from "../../middleware/auth.js";
import { prisma } from "../../utils/prisma.js";

const goalSchema = z.object({
  title: z.string().min(1),
  targetMinutes: z.number().int().positive(),
  active: z.boolean().optional(),
});

export const goalsRouter = Router();

goalsRouter.get("/", async (req: AuthenticatedRequest, res) => {
  const goals = await prisma.dailyGoal.findMany({
    where: { userId: req.userId },
    orderBy: { createdAt: "desc" },
  });
  res.json(goals);
});

goalsRouter.post("/", async (req: AuthenticatedRequest, res) => {
  const parsed = goalSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const goal = await prisma.dailyGoal.create({
    data: { userId: req.userId!, ...parsed.data },
  });
  res.status(201).json(goal);
});

export const streaksHandler = async (
  req: AuthenticatedRequest,
  res: Response,
): Promise<void> => {
  const today = new Date();
  const start = new Date(today);
  start.setDate(today.getDate() - 6);
  start.setHours(0, 0, 0, 0);

  const activities = await prisma.activity.findMany({
    where: { userId: req.userId, date: { gte: start } },
  });

  const activeDays = new Set(
    activities.map((item) => item.date.toISOString().slice(0, 10)),
  );

  let streak = 0;
  for (let i = 0; i < 7; i += 1) {
    const d = new Date(today);
    d.setDate(today.getDate() - i);
    const key = d.toISOString().slice(0, 10);
    if (activeDays.has(key)) {
      streak += 1;
    } else {
      break;
    }
  }

  res.json({ currentStreakDays: streak });
};
