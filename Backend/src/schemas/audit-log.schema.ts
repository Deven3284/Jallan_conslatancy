import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

import { v4 as uuidv4 } from 'uuid';
import { User } from './user.schema';

@Schema({ timestamps: true, collection: 'audit_log' })
export class AuditLog {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ type: String, ref: 'User' })
  actorId?: string | User;

  @Prop({ required: true })
  action: string;

  @Prop({ required: true })
  entityType: string;

  @Prop()
  entityId?: string;

  @Prop({ type: Object })
  metadata?: any;
}
export const AuditLogSchema = SchemaFactory.createForClass(AuditLog);
AuditLogSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
AuditLogSchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
