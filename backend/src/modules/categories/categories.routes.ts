import { Router } from "express";
import { z } from "zod";
import { AuthenticatedRequest } from "../../middleware/auth.js";
import { prisma } from "../../utils/prisma.js";

const categorySchema = z.object({
  name: z.string().min(1),
  color: z.string().optional(),
});

export const categoriesRouter = Router();

categoriesRouter.get("/", async (req: AuthenticatedRequest, res) => {
  const categories = await prisma.category.findMany({
    where: { userId: req.userId },
    orderBy: { name: "asc" },
  });
  res.json(categories);
});

categoriesRouter.post("/", async (req: AuthenticatedRequest, res) => {
  const parsed = categorySchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const category = await prisma.category.create({
    data: { userId: req.userId!, ...parsed.data },
  });
  res.status(201).json(category);
});

categoriesRouter.patch("/:id", async (req: AuthenticatedRequest, res) => {
  const parsed = categorySchema.partial().safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: parsed.error.flatten() });
    return;
  }

  const updated = await prisma.category.updateMany({
    where: { id: req.params.id, userId: req.userId },
    data: parsed.data,
  });
  res.json({ updated: updated.count });
});

categoriesRouter.delete("/:id", async (req: AuthenticatedRequest, res) => {
  const categoryId = req.params.id;
  const reassignTo = typeof req.query.reassignTo === "string" ? req.query.reassignTo : undefined;

  const targetCategory = await prisma.category.findFirst({
    where: { id: categoryId, userId: req.userId },
  });
  if (!targetCategory) {
    res.status(404).json({ error: "Category not found" });
    return;
  }

  const usageCount = await prisma.activity.count({
    where: { userId: req.userId, categoryId },
  });

  if (usageCount > 0 && !reassignTo) {
    res.status(409).json({
      error: "Category is used by activities. Provide reassignTo query param.",
      usageCount,
    });
    return;
  }

  if (reassignTo) {
    if (reassignTo === categoryId) {
      res.status(400).json({ error: "reassignTo cannot be the same category" });
      return;
    }

    const destination = await prisma.category.findFirst({
      where: { id: reassignTo, userId: req.userId },
    });
    if (!destination) {
      res.status(400).json({ error: "reassignTo category not found" });
      return;
    }
  }

  await prisma.$transaction(async (tx) => {
    if (reassignTo) {
      await tx.activity.updateMany({
        where: { userId: req.userId, categoryId },
        data: { categoryId: reassignTo },
      });
    }

    await tx.category.deleteMany({
      where: { id: categoryId, userId: req.userId },
    });
  });

  res.json({ deleted: 1, reassigned: usageCount });
});
