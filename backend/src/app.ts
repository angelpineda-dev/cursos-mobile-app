import cors from "cors";
import express from "express";
import { requireAuth } from "./middleware/auth.js";
import { activitiesRouter } from "./modules/activities/activities.routes.js";
import { authRouter } from "./modules/auth/auth.routes.js";
import { categoriesRouter } from "./modules/categories/categories.routes.js";
import { goalsRouter, streaksHandler } from "./modules/goals/goals.routes.js";
import { remindersRouter } from "./modules/reminders/reminders.routes.js";
import { reportsRouter } from "./modules/reports/reports.routes.js";

export const app = express();

app.use(cors());
app.use(express.json());

app.get("/health", (_req, res) => {
  res.json({ ok: true });
});

app.use("/auth", authRouter);
app.use("/activities", requireAuth, activitiesRouter);
app.use("/categories", requireAuth, categoriesRouter);
app.use("/goals", requireAuth, goalsRouter);
app.get("/streaks", requireAuth, streaksHandler);
app.use("/reports", requireAuth, reportsRouter);
app.use("/reminders", requireAuth, remindersRouter);
