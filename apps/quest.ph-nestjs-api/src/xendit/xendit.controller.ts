import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { XenditService } from './xendit.service';
import { WebhookGuard } from './guards/webhook.guard';

@Controller('xendit')
export class XenditController {
  constructor(private readonly xenditService: XenditService) {}

  @Post('webhook')
  @UseGuards(WebhookGuard)
  async handleWebhook(@Body() body: any) {
    console.log('--- WEBHOOK RECEIVED ---');
    console.log(JSON.stringify(body, null, 2));
    console.log('------------------------');

    if (body.event === 'payout.succeeded') {
        await this.xenditService.handlePayoutSucceeded(body.data);
    } else if (body.event === 'payout.failed') {
        await this.xenditService.handlePayoutFailed(body.data);
    } else if (body.status === 'PAID') {
        await this.xenditService.handleInvoicePaid(body);
    }
    return { status: 'OK' };
  }
}
