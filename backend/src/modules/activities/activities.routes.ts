import { Router } from "express";
import { z } from "zod";
import { AuthenticatedRequest } from "../../middleware/auth.js";
import { prisma } from "../../utils/prisma.js";

const activitySchema = z.object({
  title: z.string().min(1),
  durationMin: z.number().int().positive(),
  notes: z.string().optional(),
  date: z.string().datetime(),
  categoryId: z.string().optional().nullable(),
});

export const activitiesRouter = Router();

activitiesRouter.get("/", async (req: AuthenticatedRequest, res) => {
  const date = req.query.date ? new Date(String(req.query.date)) : undefined;
  const where = date
    ? {
        userId: req.userId,
        date: {
          gte: new Date(date.setHours(0, 0, 0, 0)),
          lte: new Date(date.setHours(23, 59, 59, 999)),
        },
      }
    : { userId: req.userId };

  const activities = await prisma.activity.findMany({
    where,
    orderBy: { date: "desc" },
  });
  res.json(activities);
});

activitiesRouter.post("/", async (req: AuthenticatedRequest, res) => {
  const parsed = activitySchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const activity = await prisma.activity.create({
    data: {
      userId: req.userId!,
      title: parsed.data.title,
      durationMin: parsed.data.durationMin,
      notes: parsed.data.notes,
      date: new Date(parsed.data.date),
      categoryId: parsed.data.categoryId ?? null,
    },
  });
  res.status(201).json(activity);
});

activitiesRouter.patch("/:id", async (req: AuthenticatedRequest, res) => {
  const parsed = activitySchema.partial().safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const activity = await prisma.activity.updateMany({
    where: { id: req.params.id, userId: req.userId },
    data: {
      ...parsed.data,
      ...(parsed.data.date ? { date: new Date(parsed.data.date) } : {}),
    },
  });
  res.json({ updated: activity.count });
});

activitiesRouter.delete("/:id", async (req: AuthenticatedRequest, res) => {
  const deleted = await prisma.activity.deleteMany({
    where: { id: req.params.id, userId: req.userId },
  });
  res.json({ deleted: deleted.count });
});
