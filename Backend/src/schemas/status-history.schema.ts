import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

import { v4 as uuidv4 } from 'uuid';
import { Customer } from './customer.schema';
import { ApplicationStatus } from './application-status.schema';
import { User } from './user.schema';

@Schema({ timestamps: true, collection: 'status_history' })
export class StatusHistory {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ type: String, ref: 'Customer', required: true })
  customerId: string | Customer;

  @Prop({ type: Number, ref: 'ApplicationStatus', required: true })
  statusId: number | ApplicationStatus;

  @Prop({ type: String, ref: 'User' })
  changedById?: string | User;

  @Prop()
  note?: string;

  @Prop({ default: Date.now })
  changedAt: Date;
}
export const StatusHistorySchema = SchemaFactory.createForClass(StatusHistory);
StatusHistorySchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
StatusHistorySchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
