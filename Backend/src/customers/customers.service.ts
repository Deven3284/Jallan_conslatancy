import { Injectable, NotFoundException } from '@nestjs/common';
import * as bcrypt from 'bcrypt';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Customer } from '../schemas/customer.schema';
import { User, Role } from '../schemas/user.schema';
import { PendingDocument } from '../schemas/pending-document.schema';
import { StatusHistory } from '../schemas/status-history.schema';
import { ApplicationStatus } from '../schemas/application-status.schema';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { generateUsername, generatePassword } from '../common/utils/credentials.util';
import { UpdateCustomerDto } from './dto/update-customer.dto';
import { UpdateStatusDto } from './dto/update-status.dto';
import { UpdateRemarksDto } from './dto/update-remarks.dto';
import { AddDocumentDto } from './dto/add-document.dto';
import { encryptPassword, decryptPassword } from '../common/utils/credentials-encryption.util';

@Injectable()
export class CustomersService {
  constructor(
    @InjectModel(Customer.name) private customerModel: Model<Customer>,
    @InjectModel(User.name) private userModel: Model<User>,
    @InjectModel(PendingDocument.name) private docModel: Model<PendingDocument>,
    @InjectModel(StatusHistory.name) private historyModel: Model<StatusHistory>,
    @InjectModel(ApplicationStatus.name) private statusModel: Model<ApplicationStatus>
  ) {}

  async createCustomer(dto: CreateCustomerDto) {
    let username = generateUsername(dto.fullName, dto.dateOfBirth);
    let attempts = 0;
    while (await this.userModel.findOne({ username }).exec()) {
      username = generateUsername(dto.fullName, dto.dateOfBirth);
      attempts++;
      if (attempts > 5) throw new Error('Could not generate a unique username, try again');
    }

    const plainPassword = generatePassword(dto.phoneNumber);
    const passwordHash = await bcrypt.hash(plainPassword, 10);
    const passwordEncrypted = encryptPassword(plainPassword);

    const user = await this.userModel.create({ username, passwordHash, passwordEncrypted, role: Role.customer });

    const customer = await this.customerModel.create({
      userId: user._id,
      fullName: dto.fullName,
      phoneNumber: dto.phoneNumber,
      dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : undefined,
      firmName: dto.firmName,
      loanAmount: dto.loanAmount,
      bankName: dto.bankName,
      caseHandlingExecutive: dto.caseHandlingExecutive,
      hod: dto.hod,
      customerDeadline: dto.customerDeadline ? new Date(dto.customerDeadline) : undefined,
      internalDeadline: dto.internalDeadline ? new Date(dto.internalDeadline) : undefined,
      currentStatusId: 1,
    });

    return {
      customer,
      credentials: { username, password: plainPassword },
    };
  }

  async findAll(params: { search?: string; statusId?: number; page?: number; limit?: number }) {
    const page = params.page && params.page > 0 ? params.page : 1;
    const limit = params.limit && params.limit > 0 ? params.limit : 20;
    const skip = (page - 1) * limit;

    const where: any = {};
    if (params.search) {
      where.$or = [
        { fullName: { $regex: params.search, $options: 'i' } },
        { firmName: { $regex: params.search, $options: 'i' } },
      ];
    }
    if (params.statusId) {
      where.currentStatusId = params.statusId;
    }

    const [customers, total] = await Promise.all([
      this.customerModel.find(where)
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .populate('currentStatusId')
        .exec(),
      this.customerModel.countDocuments(where).exec(),
    ]);

    const mappedCustomers = customers.map(c => {
      const doc = c.toObject() as any;
      doc.currentStatus = doc.currentStatusId;
      delete doc.currentStatusId;
      return doc;
    });

    return {
      data: mappedCustomers,
      meta: { total, page, limit, totalPages: Math.ceil(total / limit) },
    };
  }

  async findOne(id: string) {
    const customer = await this.customerModel.findById(id)
      .populate('currentStatusId')
      .populate('userId', 'username isActive lastLoginAt')
      .exec();

    if (!customer) throw new NotFoundException('Customer not found');

    const pendingDocuments = await this.docModel.find({ customerId: customer._id }).exec();

    const doc = customer.toObject() as any;
    doc.currentStatus = doc.currentStatusId;
    delete doc.currentStatusId;
    doc.user = doc.userId;
    delete doc.userId;
    (doc as any).pendingDocuments = pendingDocuments;

    return doc;
  }

  async updateProfile(id: string, dto: UpdateCustomerDto) {
    const existing = await this.customerModel.findById(id).exec();
    if (!existing) throw new NotFoundException('Customer not found');

    existing.fullName = dto.fullName ?? existing.fullName;
    existing.phoneNumber = dto.phoneNumber ?? existing.phoneNumber;
    existing.dateOfBirth = dto.dateOfBirth ? new Date(dto.dateOfBirth) : existing.dateOfBirth;
    existing.firmName = dto.firmName !== undefined ? dto.firmName : existing.firmName;
    existing.loanAmount = dto.loanAmount !== undefined ? dto.loanAmount : existing.loanAmount;
    existing.bankName = dto.bankName !== undefined ? dto.bankName : existing.bankName;
    existing.caseHandlingExecutive = dto.caseHandlingExecutive !== undefined ? dto.caseHandlingExecutive : existing.caseHandlingExecutive;
    existing.hod = dto.hod !== undefined ? dto.hod : existing.hod;
    existing.customerDeadline = dto.customerDeadline ? new Date(dto.customerDeadline) : existing.customerDeadline;
    existing.internalDeadline = dto.internalDeadline ? new Date(dto.internalDeadline) : existing.internalDeadline;

    return existing.save();
  }

  async updateStatus(id: string, dto: UpdateStatusDto, actorId: string) {
    const customer = await this.customerModel.findById(id).exec();
    if (!customer) throw new NotFoundException('Customer not found');

    customer.currentStatusId = dto.statusId;
    await customer.save();

    return this.historyModel.create({
      customerId: customer._id,
      statusId: dto.statusId,
      changedById: actorId,
      note: dto.note,
    });
  }

  async updateAdminRemarks(id: string, dto: UpdateRemarksDto) {
    const customer = await this.customerModel.findById(id).exec();
    if (!customer) throw new NotFoundException('Customer not found');

    customer.adminRemarks = dto.remarks !== undefined ? dto.remarks : customer.adminRemarks;
    return customer.save();
  }

  async addPendingDocument(customerId: string, dto: AddDocumentDto) {
    return this.docModel.create({
      customerId,
      documentName: dto.documentName,
    });
  }

  async markDocumentReceived(id: string, docId: string) {
    const doc = await this.docModel.findById(docId).exec();
    if (!doc) throw new NotFoundException('Document not found');
    doc.status = 'received';
    doc.receivedAt = new Date();
    return doc.save();
  }

  async markDocumentUnreceived(id: string, docId: string) {
    const doc = await this.docModel.findById(docId).exec();
    if (!doc) throw new NotFoundException('Document not found');
    doc.status = 'pending';
    doc.receivedAt = null as any;
    return doc.save();
  }

  async deleteDocument(id: string, docId: string) {
    return this.docModel.findByIdAndDelete(docId).exec();
  }

  async getCredentials(customerId: string) {
    const customer = await this.customerModel.findById(customerId).populate('userId').exec();
    if (!customer || !customer.userId) throw new NotFoundException('Customer or User not found');
    
    const user = customer.userId as any;
    const plainPassword = user.passwordEncrypted ? decryptPassword(user.passwordEncrypted) : null;
    return { username: user.username, password: plainPassword };
  }

  async getAllCredentials() {
    const customers = await this.customerModel.find().populate('userId').exec();
    return customers.map(c => {
      const user = c.userId as any;
      return {
        id: c._id,
        fullName: c.fullName,
        username: user?.username,
        password: user?.passwordEncrypted ? decryptPassword(user.passwordEncrypted) : null,
      };
    });
  }

  async resetPassword(customerId: string, newPasswordRaw?: string) {
    const customer = await this.customerModel.findById(customerId).exec();
    if (!customer) throw new NotFoundException('Customer not found');
    
    const plain = newPasswordRaw || generatePassword(customer.phoneNumber);
    const passwordHash = await bcrypt.hash(plain, 10);
    const passwordEncrypted = encryptPassword(plain);

    await this.userModel.findByIdAndUpdate(customer.userId, { passwordHash, passwordEncrypted }).exec();
    return { success: true, newPassword: plain };
  }

  async deleteCustomer(id: string) {
    const customer = await this.customerModel.findByIdAndDelete(id).exec();
    if (customer) {
      await this.userModel.findByIdAndDelete(customer.userId).exec();
    }
    return { success: true };
  }
}