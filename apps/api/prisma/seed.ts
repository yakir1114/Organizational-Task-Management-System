/**
 * Initial seed: creates the single super_admin from env vars (idempotent).
 * The super_admin then creates/removes admins; admins manage everyone else.
 *
 * Run with: pnpm --filter @tms/api db:seed
 */
import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main(): Promise<void> {
  const username = process.env.SUPER_ADMIN_USERNAME ?? 'superadmin';
  const password = process.env.SUPER_ADMIN_PASSWORD ?? 'ChangeMe123!';
  const fullName = process.env.SUPER_ADMIN_FULL_NAME ?? 'Super Admin';

  const existing = await prisma.user.findUnique({ where: { username } });
  if (existing) {
    console.log(`super_admin "${username}" already exists — skipping.`);
    return;
  }

  const passwordHash = await bcrypt.hash(password, 10);
  const user = await prisma.user.create({
    data: {
      username,
      passwordHash,
      fullName,
      role: 'super_admin',
    },
  });

  console.log(`Created super_admin "${user.username}" (id: ${user.id}).`);
  console.log('IMPORTANT: change the password after first login.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
