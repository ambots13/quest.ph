import { Test, TestingModule } from '@nestjs/testing';
import { PaymentsService } from './payments.service';
import { XenditService } from '../xendit/xendit.service';
import { ProfilesService } from '../profiles/profiles.service';
import { ForbiddenException, BadRequestException } from '@nestjs/common';

const mockFirestore = {
  collection: jest.fn().mockReturnThis(),
  doc: jest.fn().mockReturnThis(),
  get: jest.fn(),
  update: jest.fn().mockResolvedValue({}),
};

const mockAuth = {
  getUser: jest.fn().mockResolvedValue({ email: 'test@example.com' }),
};

const mockFirebaseAdmin = {
  firestore: () => mockFirestore,
  auth: () => mockAuth,
};

const mockXenditService = {
  createInvoice: jest.fn(),
  createPayout: jest.fn(),
};

const mockProfilesService = {
  getPaymentDetails: jest.fn(),
};

describe('PaymentsService', () => {
  let service: PaymentsService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        PaymentsService,
        { provide: 'FIREBASE_ADMIN', useValue: mockFirebaseAdmin },
        { provide: XenditService, useValue: mockXenditService },
        { provide: ProfilesService, useValue: mockProfilesService },
      ],
    }).compile();

    service = module.get<PaymentsService>(PaymentsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('fundJob', () => {
    it('should create an invoice if conditions are met', async () => {
      mockFirestore.get.mockResolvedValue({
        exists: true,
        data: () => ({ postedBy: 'user1', budget: 1000, paymentStatus: 'unfunded', title: 'Test Job' }),
      });
      mockXenditService.createInvoice.mockResolvedValue({ id: 'inv_123', invoiceUrl: 'http://url' });

      const result = await service.fundJob('user1', 'job1');

      expect(result).toEqual({ invoiceUrl: 'http://url' });
      expect(mockFirestore.update).toHaveBeenCalledWith({
        invoiceId: 'inv_123',
        invoiceUrl: 'http://url',
        paymentStatus: 'pending_payment',
      });
    });

    it('should throw ForbiddenException if user is not owner', async () => {
      mockFirestore.get.mockResolvedValue({
        exists: true,
        data: () => ({ postedBy: 'other_user', budget: 1000 }),
      });

      await expect(service.fundJob('user1', 'job1')).rejects.toThrow(ForbiddenException);
    });
  });

  describe('releaseFunds', () => {
    it('should release funds if job is funded and freelancer has details', async () => {
      mockFirestore.get.mockResolvedValue({
        exists: true,
        data: () => ({ 
            postedBy: 'user1', 
            budget: 1000, 
            paymentStatus: 'funded', 
            acceptedFreelancerId: 'freelancer1' 
        }),
      });
      mockProfilesService.getPaymentDetails.mockResolvedValue({ bankCode: 'BCA', accountNumber: '123' });
      mockXenditService.createPayout.mockResolvedValue({ id: 'payout_123' });

      const result = await service.releaseFunds('user1', 'job1');

      expect(result).toEqual({ message: 'Funds release initiated', payoutId: 'payout_123' });
      expect(mockFirestore.update).toHaveBeenCalledWith({
        paymentStatus: 'released',
        payoutId: 'payout_123',
      });
    });

    it('should throw BadRequest if job not funded', async () => {
        mockFirestore.get.mockResolvedValue({
            exists: true,
            data: () => ({ postedBy: 'user1', paymentStatus: 'unfunded' }),
        });
        await expect(service.releaseFunds('user1', 'job1')).rejects.toThrow(BadRequestException);
    });
  });
});
