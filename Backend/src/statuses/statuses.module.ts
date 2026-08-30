import { Module } from '@nestjs/common';
import { StatusesController } from './statuses.controller';
import { StatusesService } from './statuses.service';
import { MongooseModule } from '@nestjs/mongoose';
import { ApplicationStatus, ApplicationStatusSchema } from '../schemas/application-status.schema';

@Module({
  imports: [MongooseModule.forFeature([{ name: ApplicationStatus.name, schema: ApplicationStatusSchema }])],
  controllers: [StatusesController],
  providers: [StatusesService],
})
export class StatusesModule {}
