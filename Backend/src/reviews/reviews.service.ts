import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Review } from '../schemas/review.schema';
import { Customer } from '../schemas/customer.schema';

@Injectable()
export class ReviewsService {
  constructor(
    @InjectModel(Review.name) private reviewModel: Model<Review>,
    @InjectModel(Customer.name) private customerModel: Model<Customer>,
  ) {}

  async createOrUpdateReview(userId: string, rating: number, comment?: string) {
    const customer = await this.customerModel.findOne({ userId }).exec();

    if (!customer) {
      throw new NotFoundException('Customer profile not found for this user');
    }

    const existingReview = await this.reviewModel.findOne({ customerId: customer._id }).exec();

    if (existingReview) {
      existingReview.rating = rating;
      existingReview.comment = comment;
      return existingReview.save();
    }

    return this.reviewModel.create({
      customerId: customer._id,
      rating,
      comment,
    });
  }

  async getAllReviews() {
    return this.reviewModel.find()
      .sort({ createdAt: -1 })
      .populate('customerId', 'fullName firmName')
      .exec()
      .then(docs => docs.map(doc => {
         const obj = doc.toObject() as any;
         // Remap customerId to customer to match the old Prisma API expected by the frontend
         obj.customer = obj.customerId;
         delete obj.customerId;
         return obj;
      }));
  }
}
