import { Module } from '@nestjs/common';
import { CustomerController } from './customer.controller';
import { CustomerService } from './customer.service';
import { MongooseModule } from '@nestjs/mongoose';
import { Customer, CustomerSchema } from '../schemas/customer.schema';
import { PendingDocument, PendingDocumentSchema } from '../schemas/pending-document.schema';
import { ApplicationStatus, ApplicationStatusSchema } from '../schemas/application-status.schema';

@Module({
  imports: [MongooseModule.forFeature([
    { name: Customer.name, schema: CustomerSchema },
    { name: PendingDocument.name, schema: PendingDocumentSchema },
    { name: ApplicationStatus.name, schema: ApplicationStatusSchema }
  ])],
  controllers: [CustomerController],
  providers: [CustomerService],
})
export class CustomerModule {}
