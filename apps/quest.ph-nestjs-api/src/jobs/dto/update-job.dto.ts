import { IsString, IsNumber, IsArray, IsOptional, IsNotEmpty, IsBoolean, IsEnum, ValidateNested, IsObject } from 'class-validator';
import { Type } from 'class-transformer';
import { DisputeStatus, OfferDto } from './job.dto'; // Import DisputeStatus and OfferDto

export class UpdateJobDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  title?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  description?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  category?: string;

  @IsOptional()
  @IsNumber()
  budget?: number;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  currency?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  timeline?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  requiredSkills?: string[];

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  status?: string;

  @IsOptional()
  @IsString()
  acceptedFreelancerId?: string;

  @IsOptional()
  @IsBoolean()
  completedByClient?: boolean;

  @IsOptional()
  @IsBoolean()
  completedByFreelancer?: boolean;

  @IsEnum(DisputeStatus)
  @IsOptional()
  disputeStatus?: DisputeStatus;

  @IsString()
  @IsOptional()
  disputeTriggeredBy?: string;

  @IsOptional()
  @Type(() => Date)
  disputeTriggeredAt?: Date;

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

