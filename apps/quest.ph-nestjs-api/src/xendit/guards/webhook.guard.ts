import { CanActivate, ExecutionContext, Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class WebhookGuard implements CanActivate {
  constructor(private readonly configService: ConfigService) {}

  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest();
    const token = request.headers['x-callback-token'];
    const expectedToken = this.configService.get<string>('XENDIT_CALLBACK_TOKEN');

    if (token !== expectedToken) {
      throw new UnauthorizedException('Invalid callback token');
    }
    return true;
  }
}
