import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { ApplicationStatus } from '../schemas/application-status.schema';

@Injectable()
export class StatusesService {
  constructor(@InjectModel(ApplicationStatus.name) private statusModel: Model<ApplicationStatus>) {}

  async findAll() {
    return this.statusModel.find({ isActive: true }).sort({ sortOrder: 1 }).exec();
  }
}