import { z } from "zod";

export const PropertyQuerySchema = z.object({
  q: z.string().optional(),
  type: z.enum(["apartment","villa","office","land"]).optional(),
  status: z.enum(["sale","rent"]).optional(),
  minPrice: z.coerce.number().optional(),
  maxPrice: z.coerce.number().optional()
});

export const LeadSchema = z.object({
  property_id: z.string().min(1),
  name: z.string().min(2),
  phone: z.string().min(5),
  note: z.string().optional(),
  source: z.string().optional()
});