import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

import { v4 as uuidv4 } from 'uuid';
import { Customer } from './customer.schema';

@Schema({ timestamps: true, collection: 'pending_documents' })
export class PendingDocument {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ type: String, ref: 'Customer', required: true })
  customerId: string | Customer;

  @Prop({ required: true })
  documentName: string;

  @Prop({ default: 'pending' })
  status: string;

  @Prop({ default: Date.now })
  requestedAt: Date;

  @Prop()
  receivedAt?: Date;
}
export const PendingDocumentSchema = SchemaFactory.createForClass(PendingDocument);
PendingDocumentSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
PendingDocumentSchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
