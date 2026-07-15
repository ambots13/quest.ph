import {
  Controller,
  Post,
  UseGuards,
  Request,
  Body,
  HttpException,
  HttpStatus,
  Put,
  Get,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ProfilesService } from './profiles.service';
import { CreatePaymentDetailsDto } from './dto/create-payment-details.dto';

@Controller('profiles')
export class ProfilesController {
  constructor(private readonly profilesService: ProfilesService) {}

  @UseGuards(JwtAuthGuard)
  @Post('generate-upload-url')
  async generateUploadUrl(@Request() req, @Body() body: { fileName: string }) {
    if (!body.fileName) {
      throw new HttpException('fileName is required', HttpStatus.BAD_REQUEST);
    }

    const userId = req.user.uid;
    const signedUrl = await this.profilesService.generateUploadUrl(
      userId,
      body.fileName,
    );
    const publicUrl = this.profilesService.getPublicUrl(userId, body.fileName);

    return { signedUrl, publicUrl };
  }

  @UseGuards(JwtAuthGuard)
  @Put('payment-details')
  async savePaymentDetails(
    @Request() req,
    @Body() createPaymentDetailsDto: CreatePaymentDetailsDto,
  ) {
    const userId = req.user.uid;
    return this.profilesService.savePaymentDetails(userId, createPaymentDetailsDto);
  }

  @UseGuards(JwtAuthGuard)
  @Get('payment-details')
  async getPaymentDetails(@Request() req) {
    const userId = req.user.uid;
    const details = await this.profilesService.getPaymentDetails(userId);
    if (!details) {
      return {};
    }
    return details;
  }
}
