import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { StaffProfile } from '../schemas/staff-profile.schema';

@Injectable()
export class StaffService {
  constructor(@InjectModel(StaffProfile.name) private staffModel: Model<StaffProfile>) {}

  async findAll() {
    return this.staffModel.find().sort({ fullName: 1 }).exec();
  }

  async create(data: { fullName: string; designation?: string; phoneNumber?: string; email?: string }) {
    return this.staffModel.create(data);
  }
}