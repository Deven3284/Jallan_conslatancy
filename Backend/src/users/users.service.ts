import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { User } from '../schemas/user.schema';

@Injectable()
export class UsersService {
  constructor(@InjectModel(User.name) private userModel: Model<User>) {}

  async findByUsername(username: string) {
    return this.userModel.findOne({ username }).exec();
  }

  async updateLastLogin(userId: string) {
    return this.userModel.findByIdAndUpdate(userId, { lastLoginAt: new Date() }).exec();
  }
}