import { Test, TestingModule } from '@nestjs/testing';
import { XenditService } from './xendit.service';
import { ConfigService } from '@nestjs/config';

const mockFirestore = {
  collection: jest.fn().mockReturnThis(),
  doc: jest.fn().mockReturnThis(),
  runTransaction: jest.fn(),
  update: jest.fn(),
};

const mockFirebaseAdmin = {
  firestore: () => mockFirestore,
};

const mockConfigService = {
  get: jest.fn((key: string) => {
    if (key === 'XENDIT_SECRET_KEY') return 'xnd_mock_key';
    return null;
  }),
};

describe('XenditService', () => {
  let service: XenditService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        XenditService,
        { provide: ConfigService, useValue: mockConfigService },
        { provide: 'FIREBASE_ADMIN', useValue: mockFirebaseAdmin },
      ],
    }).compile();

    service = module.get<XenditService>(XenditService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  it('should initialize Xendit client on module init', () => {
    service.onModuleInit();
    expect(service.getInvoiceClient()).toBeDefined();
  });

  describe('handlePayoutSucceeded', () => {
    it('should update job status to paid_out', async () => {
      const data = { reference_id: 'payout-job123' };
      mockFirestore.runTransaction.mockImplementation(async (callback) => {
        const transaction = {
            get: jest.fn().mockResolvedValue({
                exists: true,
                data: () => ({ paymentStatus: 'released' }),
            }),
            update: jest.fn(),
        };
        await callback(transaction);
        expect(transaction.update).toHaveBeenCalledWith(expect.anything(), expect.objectContaining({
            paymentStatus: 'paid_out',
        }));
      });

      await service.handlePayoutSucceeded(data);
      expect(mockFirestore.runTransaction).toHaveBeenCalled();
    });
  });
});
