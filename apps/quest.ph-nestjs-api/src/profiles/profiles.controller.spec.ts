import { Test, TestingModule } from '@nestjs/testing';
import { ProfilesController } from './profiles.controller';
import { ProfilesService } from './profiles.service';
import { CreatePaymentDetailsDto } from './dto/create-payment-details.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

describe('ProfilesController', () => {
  let controller: ProfilesController;
  let service: ProfilesService;

  const mockProfilesService = {
    savePaymentDetails: jest.fn().mockResolvedValue({ message: 'Success' }),
    getPaymentDetails: jest.fn().mockResolvedValue({ bankCode: 'BCA', accountNumber: '123', holderName: 'John' }),
    generateUploadUrl: jest.fn(),
    getPublicUrl: jest.fn(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ProfilesController],
      providers: [
        {
          provide: ProfilesService,
          useValue: mockProfilesService,
        },
      ],
    })
    .overrideGuard(JwtAuthGuard)
    .useValue({ canActivate: () => true })
    .compile();

    controller = module.get<ProfilesController>(ProfilesController);
    service = module.get<ProfilesService>(ProfilesService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('savePaymentDetails', () => {
    it('should call service.savePaymentDetails with correct params', async () => {
      const dto: CreatePaymentDetailsDto = {
        bankCode: 'BCA',
        accountNumber: '123456',
        holderName: 'John Doe',
      };
      const req = { user: { uid: 'user123' } };

      const result = await controller.savePaymentDetails(req, dto);

      expect(service.savePaymentDetails).toHaveBeenCalledWith('user123', dto);
      expect(result).toEqual({ message: 'Success' });
    });
  });

  describe('getPaymentDetails', () => {
    it('should return details from service', async () => {
      const req = { user: { uid: 'user123' } };
      const result = await controller.getPaymentDetails(req);
      
      expect(service.getPaymentDetails).toHaveBeenCalledWith('user123');
      expect(result).toEqual({ bankCode: 'BCA', accountNumber: '123', holderName: 'John' });
    });
  });
});