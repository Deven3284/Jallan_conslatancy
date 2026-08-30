import { Module } from '@nestjs/common';
import { CustomersController } from './customers.controller';
import { CustomersService } from './customers.service';
import { MongooseModule } from '@nestjs/mongoose';
import { Customer, CustomerSchema } from '../schemas/customer.schema';
import { User, UserSchema } from '../schemas/user.schema';
import { PendingDocument, PendingDocumentSchema } from '../schemas/pending-document.schema';
import { StatusHistory, StatusHistorySchema } from '../schemas/status-history.schema';
import { ApplicationStatus, ApplicationStatusSchema } from '../schemas/application-status.schema';

@Module({
  imports: [MongooseModule.forFeature([
    { name: Customer.name, schema: CustomerSchema },
    { name: User.name, schema: UserSchema },
    { name: PendingDocument.name, schema: PendingDocumentSchema },
    { name: StatusHistory.name, schema: StatusHistorySchema },
    { name: ApplicationStatus.name, schema: ApplicationStatusSchema }
  ])],
  controllers: [CustomersController],
  providers: [CustomersService],
})
export class CustomersModule {}
