import { IsBoolean, IsDate, IsEnum, IsNumber, IsObject, IsOptional, IsString, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';

export enum DisputeStatus {
  NONE = 'none',
  TRIGGERED = 'triggered',
  NEGOTIATING = 'negotiating',
  ARBITRATION = 'arbitration',
  RESOLVED = 'resolved',
}

export class OfferDto {
  @IsNumber()
  amount: number;

  @IsString()
  madeBy: string; // userId

  @IsDate()
  @Type(() => Date)
  timestamp: Date;
}

export class ResolutionOutcomeDto {
  @IsEnum(['negotiated', 'arbitrated', 'auto-forfeit'])
  type: 'negotiated' | 'arbitrated' | 'auto-forfeit';

  @IsOptional()
  @IsObject()
  outcome?: any; // Specifics of the resolution, e.g., final payout split
}

export class JobDto {
  @IsString()
  id: string;

  @IsString()
  title: string;

  @IsString()
  description: string;

  @IsString()
  postedBy: string;

  @IsString()
  @IsOptional()
  acceptedFreelancerId?: string;

  @IsNumber()
  budget: number;

  @IsEnum(DisputeStatus)
  @IsOptional()
  disputeStatus?: DisputeStatus;

  @IsString()
  @IsOptional()
  disputeTriggeredBy?: string;

  @IsDate()
  @IsOptional()
  @Type(() => Date)
  disputeTriggeredAt?: Date;

  @IsDate()
  @IsOptional()
  @Type(() => Date)
  negotiationExpiry?: Date;

  @IsObject()
  @IsOptional()
  @ValidateNested()
  @Type(() => OfferDto)
  lastOffer?: OfferDto;

  @IsNumber()
  @IsOptional()
  adminFeePercentage?: number;

  @IsBoolean()
  @IsOptional()
  fundsLocked?: boolean;
}
