import { Test, TestingModule } from '@nestjs/testing';
import { DisputesService } from './disputes.service';

const mockFirestore = {
  collection: jest.fn().mockReturnThis(),
  doc: jest.fn().mockReturnThis(),
  get: jest.fn(),
  update: jest.fn(),
  set: jest.fn(),
  runTransaction: jest.fn(),
  batch: jest.fn(),
};

const mockFirebaseAdmin = {
  firestore: jest.fn().mockReturnValue(mockFirestore),
};

describe('DisputesService', () => {
  let service: DisputesService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        DisputesService,
        {
          provide: 'FIREBASE_ADMIN',
          useValue: mockFirebaseAdmin,
        },
      ],
    }).compile();

    service = module.get<DisputesService>(DisputesService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});