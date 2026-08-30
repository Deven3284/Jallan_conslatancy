import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

import { v4 as uuidv4 } from 'uuid';
import { User } from './user.schema';

@Schema({ timestamps: true, collection: 'staff_profiles' })
export class StaffProfile {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ type: String, ref: 'User', unique: true })
  userId: string | User;

  @Prop({ required: true })
  fullName: string;

  @Prop()
  designation?: string;

  @Prop()
  phoneNumber?: string;

  @Prop()
  email?: string;
}
export const StaffProfileSchema = SchemaFactory.createForClass(StaffProfile);
StaffProfileSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
StaffProfileSchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
