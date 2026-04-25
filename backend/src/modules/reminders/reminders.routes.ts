import { Router } from "express";
import { z } from "zod";
import { AuthenticatedRequest } from "../../middleware/auth.js";
import { prisma } from "../../utils/prisma.js";

const reminderSchema = z.object({
  title: z.string().min(1),
  timeOfDay: z.string().regex(/^\d{2}:\d{2}$/),
  enabled: z.boolean().optional(),
});

export const remindersRouter = Router();

remindersRouter.get("/", async (req: AuthenticatedRequest, res) => {
  const reminders = await prisma.reminder.findMany({
    where: { userId: req.userId },
    orderBy: { createdAt: "desc" },
  });
  res.json(reminders);
});

remindersRouter.post("/", async (req: AuthenticatedRequest, res) => {
  const parsed = reminderSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const reminder = await prisma.reminder.create({
    data: { userId: req.userId!, ...parsed.data },
  });
  res.status(201).json(reminder);
});

remindersRouter.patch("/:id", async (req: AuthenticatedRequest, res) => {
  const parsed = reminderSchema.partial().safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const updated = await prisma.reminder.updateMany({
    where: { id: req.params.id, userId: req.userId },
    data: parsed.data,
  });
  res.json({ updated: updated.count });
});
