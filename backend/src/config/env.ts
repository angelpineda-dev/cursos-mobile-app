import dotenv from "dotenv";
import { z } from "zod";

dotenv.config();

const EnvSchema = z.object({
  PORT: z.coerce.number().default(4000),
  JWT_SECRET: z.string().min(8),
  DATABASE_URL: z.string().min(1),
});

export const env = EnvSchema.parse(process.env);
