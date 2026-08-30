import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';


@Schema({ collection: 'application_statuses' })
export class ApplicationStatus {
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
ApplicationStatusSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
ApplicationStatusSchema.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    (ret as any).id = ret._id;
    delete (ret as any)._id;
    delete (ret as any).__v;
  }
});
