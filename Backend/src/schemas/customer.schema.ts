import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

import { v4 as uuidv4 } from 'uuid';
import { User } from './user.schema';
import { ApplicationStatus } from './application-status.schema';

@Schema({ timestamps: true, collection: 'customers' })
export class Customer {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ type: String, ref: 'User', unique: true, required: true })
  userId: string | User;

  @Prop({ required: true })
  fullName: string;

  @Prop({ required: true })
  phoneNumber: string;

  @Prop()
  dateOfBirth?: Date;

  @Prop()
  firmName?: string;

  @Prop()
  loanAmount?: number;

  @Prop()
  bankName?: string;

  @Prop()
  caseHandlingExecutive?: string;

  @Prop()
  hod?: string;

  @Prop({ type: Number, ref: 'ApplicationStatus', default: 1 })
  currentStatusId: number | ApplicationStatus;

  @Prop()
  customerDeadline?: Date;

  @Prop()
  internalDeadline?: Date;

  @Prop()
  adminRemarks?: string;

  @Prop()
  customerRemarks?: string;
}
export const CustomerSchema = SchemaFactory.createForClass(Customer);
CustomerSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
CustomerSchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
