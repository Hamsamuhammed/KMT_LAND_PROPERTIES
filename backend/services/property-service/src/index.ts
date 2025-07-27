import express from 'express';
import { PrismaClient } from '@prisma/client';
import { z } from 'zod';
import jwt from 'jsonwebtoken';

const app = express();
const prisma = new PrismaClient();

app.use(express.json());

// JWT Middleware (تأمين Endpoints)
app.use((req, res, next) => {
  if (req.headers.authorization) {
    try {
      req.user = jwt.verify(req.headers.authorization.split(' ')[1], process.env.JWT_SECRET || "secret");
    } catch {
      return res.status(401).json({ error: "Unauthorized" });
    }
  }
  next();
});

// زود كل Routes المطلوبة لإدارة العقارات
app.get('/properties', async (req, res) => {
  const properties = await prisma.property.findMany();
  res.json(properties);
});

app.post('/properties', async (req, res) => {
  // تحقق متقدم للمدخلات
  const PropertySchema = z.object({
    title: z.string().min(3),
    price: z.number().positive(),
    location: z.string(),
    status: z.string(),
    images: z.array(z.string())
  });
  try {
    const validated = PropertySchema.parse(req.body);
    const prop = await prisma.property.create({ data: validated });
    res.json(prop);
  } catch (e) {
    res.status(400).json({ error: e.message });
  }
});

// مزيد من الـ CRUD حسب الحاجة...

app.listen(4001, () => console.log('Property Service running on 4001'));
