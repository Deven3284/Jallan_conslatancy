import { Module } from '@nestjs/common';
import { StaffController } from './staff.controller';
import { StaffService } from './staff.service';
import { MongooseModule } from '@nestjs/mongoose';
import { StaffProfile, StaffProfileSchema } from '../schemas/staff-profile.schema';

@Module({
  imports: [MongooseModule.forFeature([{ name: StaffProfile.name, schema: StaffProfileSchema }])],
  controllers: [StaffController],
  providers: [StaffService],
})
export class StaffModule {}
