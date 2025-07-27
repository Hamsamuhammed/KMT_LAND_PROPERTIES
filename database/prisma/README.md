# قاعدة بيانات KMT Land Properties

## إعداد سريع
1. ضع متغير البيئة DATABASE_URL في ملف .env
2. شغل أوامر Prisma:
   npx prisma migrate deploy
3. زرع بيانات أولية:
   npx ts-node prisma/seed.ts
