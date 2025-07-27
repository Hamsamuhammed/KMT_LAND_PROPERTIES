import { PrismaClient } from '@prisma/client';
const prisma = new PrismaClient();

async function main() {
  await prisma.user.upsert({
    where: { email: 'admin@kmt.com' },
    update: {},
    create: {
      name: "Admin",
      email: 'admin@kmt.com',
      password: "123456789", // استخدمي hash فعلي في الإنتاج!
      isAdmin: true,
    }
  });
}

main()
  .catch(e => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
