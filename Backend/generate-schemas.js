const fs = require('fs');
const path = require('path');

const schemasDir = path.join(__dirname, 'src', 'schemas');
if (!fs.existsSync(schemasDir)) {
  fs.mkdirSync(schemasDir);
}

const schemas = {
  'user.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';

export enum Role {
  admin = 'admin',
  employee = 'employee',
  customer = 'customer',
}

@Schema({ timestamps: true, collection: 'users' })
export class User extends Document {
  @Prop({ type: String, default: uuidv4 })
  _id: string;

  @Prop({ required: true, unique: true })
  username: string;

  @Prop({ required: true })
  passwordHash: string;

  @Prop()
  passwordEncrypted?: string;

  @Prop({ type: String, enum: Role, required: true })
  role: Role;

  @Prop({ default: true })
  isActive: boolean;

  @Prop()
  lastLoginAt?: Date;
}
export const UserSchema = SchemaFactory.createForClass(User);
`,

  'staff-profile.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import { User } from './user.schema';

@Schema({ timestamps: true, collection: 'staff_profiles' })
export class StaffProfile extends Document {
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
`,

  'application-status.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

@Schema({ collection: 'application_statuses' })
export class ApplicationStatus extends Document {
  @Prop({ type: Number })
  _id: number; // Was Int in Prisma

  @Prop({ required: true, unique: true })
  name: string;

  @Prop({ required: true })
  sortOrder: number;

  @Prop({ default: true })
  isActive: boolean;
}
export const ApplicationStatusSchema = SchemaFactory.createForClass(ApplicationStatus);
`,

  'customer.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import { User } from './user.schema';
import { ApplicationStatus } from './application-status.schema';

@Schema({ timestamps: true, collection: 'customers' })
export class Customer extends Document {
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
`,

  'pending-document.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import { Customer } from './customer.schema';

@Schema({ timestamps: true, collection: 'pending_documents' })
export class PendingDocument extends Document {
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
`,

  'status-history.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import { Customer } from './customer.schema';
import { ApplicationStatus } from './application-status.schema';
import { User } from './user.schema';

@Schema({ timestamps: true, collection: 'status_history' })
export class StatusHistory extends Document {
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
`,

  'audit-log.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import { User } from './user.schema';

@Schema({ timestamps: true, collection: 'audit_log' })
export class AuditLog extends Document {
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
`,

  'review.schema.ts': `import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import { Customer } from './customer.schema';

@Schema({ timestamps: true, collection: 'reviews' })
export class Review extends Document {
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
`
};

for (const [filename, content] of Object.entries(schemas)) {
  fs.writeFileSync(path.join(schemasDir, filename), content);
  console.log('Created ' + filename);
}
