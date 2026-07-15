import { Controller, Post, Get, Body, UseGuards, Param, Request, Query } from '@nestjs/common';
import { DisputesService } from './disputes.service';
import { CreateDisputeDto } from './dto/create-dispute.dto';
import { MakeOfferDto } from './dto/make-offer.dto';
import { ResolveArbitrationDto } from './dto/resolve-arbitration.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { AdminGuard } from '../auth/guards/admin.guard';
import { DisputeStatus } from '../jobs/dto/job.dto';

@Controller('disputes')
@UseGuards(JwtAuthGuard)
export class DisputesController {
  constructor(private readonly disputesService: DisputesService) {}

  @Get()
  @UseGuards(AdminGuard)
  async findAll(@Query('status') status?: DisputeStatus) {
    return this.disputesService.findAll(status);
  }

  @Post('trigger')
  async triggerDispute(
    @Body() createDisputeDto: CreateDisputeDto,
    @Request() req,
  ) {
    const { jobId } = createDisputeDto;
    return this.disputesService.triggerDispute(jobId, req.user.uid);
  }

  @Post(':disputeId/offer')
  async makeOffer(
    @Param('disputeId') disputeId: string,
    @Body() makeOfferDto: MakeOfferDto,
    @Request() req,
  ) {
    const { amount } = makeOfferDto;
    return this.disputesService.makeOffer(disputeId, req.user.uid, amount);
  }

  @Post(':disputeId/accept')
  async acceptOffer(
    @Param('disputeId') disputeId: string,
    @Request() req,
  ) {
    return this.disputesService.acceptOffer(disputeId, req.user.uid);
  }

  @Post(':disputeId/request-arbitration')
  async requestArbitration(
    @Param('disputeId') disputeId: string,
    @Request() req,
  ) {
    return this.disputesService.requestArbitration(disputeId, req.user.uid);
  }

  @Post(':disputeId/resolve-arbitration')
  @UseGuards(AdminGuard)
  async resolveArbitration(
    @Param('disputeId') disputeId: string,
    @Body() resolveArbitrationDto: ResolveArbitrationDto,
    @Request() req,
  ) {
    const { winningPartyId, adminNotes } = resolveArbitrationDto;
    return this.disputesService.resolveArbitration(disputeId, req.user.uid, winningPartyId, adminNotes);
  }
}