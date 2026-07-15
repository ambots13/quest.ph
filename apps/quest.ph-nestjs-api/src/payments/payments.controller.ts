import { Controller, Post, Body, UseGuards, Request } from '@nestjs/common';
import { PaymentsService } from './payments.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @UseGuards(JwtAuthGuard)
  @Post('fund')
  async fundJob(@Request() req, @Body() body: { jobId: string }) {
    const userId = req.user.uid;
    return this.paymentsService.fundJob(userId, body.jobId);
  }

  @UseGuards(JwtAuthGuard)
  @Post('release')
  async releaseFunds(@Request() req, @Body() body: { jobId: string }) {
    const userId = req.user.uid;
    return this.paymentsService.releaseFunds(userId, body.jobId);
  }
}
