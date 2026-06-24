import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './prisma/prisma.module';
import { HealthController } from './health/health.controller';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    // Domain modules (auth, users, hierarchy, tasks, ...) are added per milestone.
  ],
  controllers: [HealthController],
})
export class AppModule {}
