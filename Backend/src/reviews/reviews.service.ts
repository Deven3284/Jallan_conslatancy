import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ReviewsService {
  constructor(private prisma: PrismaService) {}

  async createOrUpdateReview(userId: string, rating: number, comment?: string) {
    const customer = await this.prisma.customer.findUnique({
      where: { userId },
    });

    if (!customer) {
      throw new NotFoundException('Customer profile not found for this user');
    }

    const existingReview = await this.prisma.review.findFirst({
      where: { customerId: customer.id },
    });

    if (existingReview) {
      return this.prisma.review.update({
        where: { id: existingReview.id },
        data: { rating, comment },
      });
    }

    return this.prisma.review.create({
      data: {
        customerId: customer.id,
        rating,
        comment,
      },
    });
  }

  async getAllReviews() {
    return this.prisma.review.findMany({
      orderBy: { createdAt: 'desc' },
      include: {
        customer: {
          select: {
            fullName: true,
            firmName: true,
          },
        },
      },
    });
  }
}
