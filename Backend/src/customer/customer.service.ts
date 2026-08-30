import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Customer } from '../schemas/customer.schema';
import { PendingDocument } from '../schemas/pending-document.schema';
import { ApplicationStatus } from '../schemas/application-status.schema';
import { UpdateCustomerRemarksDto } from './dto/update-customer-remarks.dto';

@Injectable()
export class CustomerService {
  constructor(
    @InjectModel(Customer.name) private customerModel: Model<Customer>,
    @InjectModel(PendingDocument.name) private docModel: Model<PendingDocument>,
    @InjectModel(ApplicationStatus.name) private statusModel: Model<ApplicationStatus>
  ) {}

  async getMyProfile(userId: string) {
    const customer = await this.customerModel.findOne({ userId })
      .populate('currentStatusId')
      .exec();

    if (!customer) {
      throw new NotFoundException('Customer profile not found');
    }

    const pendingDocuments = await this.docModel.find({ customerId: customer._id })
      .sort({ requestedAt: -1 })
      .exec();

    return {
      fullName: customer.fullName,
      phoneNumber: customer.phoneNumber,
      dateOfBirth: customer.dateOfBirth,
      firmName: customer.firmName,
      loanAmount: customer.loanAmount,
      bankName: customer.bankName,
      caseHandlingExecutive: customer.caseHandlingExecutive,
      hod: customer.hod,
      currentStatus: (customer.currentStatusId as any)?.name || 'Unknown',
      pendingDocuments: pendingDocuments.map((doc) => ({
        documentName: doc.documentName,
        status: doc.status,
      })),
      customerDeadline: customer.customerDeadline,
      internalDeadline: customer.internalDeadline,
      adminRemarks: customer.adminRemarks,
      customerRemarks: customer.customerRemarks,
    };
  }

  async updateMyRemarks(userId: string, dto: UpdateCustomerRemarksDto) {
    const customer = await this.customerModel.findOne({ userId }).exec();
    if (!customer) {
      throw new NotFoundException('Customer profile not found');
    }

    customer.customerRemarks = dto.remarks;
    await customer.save();

    return { success: true, customerRemarks: dto.remarks };
  }
}