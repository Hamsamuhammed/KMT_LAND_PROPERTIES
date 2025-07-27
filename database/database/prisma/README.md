# قاعدة بيانات KMT Land Properties

## الإعداد السريع
1. ضع متغير البيئة `DATABASE_URL` في ملف `.env`
2. شغل أوامر Prisma لتجهيز القاعدة:
   npx prisma migrate deploy
3. زرع بيانات أولية (اختياري):
   npx ts-node prisma/seed.ts
