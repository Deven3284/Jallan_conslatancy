import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

import { v4 as uuidv4 } from 'uuid';
import { Customer } from './customer.schema';

@Schema({ timestamps: true, collection: 'reviews' })
export class Review {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ type: String, ref: 'Customer', required: true })
  customerId: string | Customer;

  @Prop({ required: true })
  rating: number;

  @Prop()
  comment?: string;
}
export const ReviewSchema = SchemaFactory.createForClass(Review);
ReviewSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
ReviewSchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
