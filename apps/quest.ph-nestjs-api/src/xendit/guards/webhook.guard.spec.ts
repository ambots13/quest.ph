import { WebhookGuard } from './webhook.guard';
import { ConfigService } from '@nestjs/config';
import { UnauthorizedException } from '@nestjs/common';

describe('WebhookGuard', () => {
  let guard: WebhookGuard;
  let configService: ConfigService;

  beforeEach(() => {
    configService = {
      get: jest.fn().mockReturnValue('secret_token'),
    } as any;
    guard = new WebhookGuard(configService);
  });

  it('should allow if token matches', () => {
    const context = {
      switchToHttp: () => ({
        getRequest: () => ({
          headers: { 'x-callback-token': 'secret_token' },
        }),
      }),
    } as any;
    expect(guard.canActivate(context)).toBe(true);
  });

  it('should throw UnauthorizedException if token does not match', () => {
    const context = {
      switchToHttp: () => ({
        getRequest: () => ({
          headers: { 'x-callback-token': 'wrong_token' },
        }),
      }),
    } as any;
    expect(() => guard.canActivate(context)).toThrow(UnauthorizedException);
  });
});
