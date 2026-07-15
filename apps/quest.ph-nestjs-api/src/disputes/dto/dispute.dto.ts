import { IsString, IsEnum, IsDate, ValidateNested, IsOptional, IsArray, IsObject, IsBoolean, IsNumber } from 'class-validator';
import { Type } from 'class-transformer';
import { OfferDto, ResolutionOutcomeDto, DisputeStatus } from '../../jobs/dto/job.dto';

export class DisputeDto {
  @IsString()
  id: string;

  @IsString()
  jobId: string;

  @IsString()
  clientId: string;

  @IsString()
  freelancerId: string;

  @IsEnum(DisputeStatus)
  status: DisputeStatus;

  @IsString()
  triggeredBy: string;

  @IsDate()
  @Type(() => Date)
  triggeredAt: Date;

  @IsDate()
  @Type(() => Date)
  negotiationExpiry: Date;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => OfferDto)
  offers: OfferDto[];

  @IsObject()
  @IsOptional()
  @ValidateNested()
  @Type(() => OfferDto)
  lastOffer?: OfferDto;

  @IsObject()
  @IsOptional()
  @ValidateNested()
  @Type(() => ResolutionOutcomeDto)
  resolution?: ResolutionOutcomeDto;

  @IsString()
  @IsOptional()
  adminNotes?: string;

  @IsBoolean()
  @IsOptional()
  fundsLocked?: boolean;

  @IsNumber()
  @IsOptional()
  adminFeePercentage?: number;
}
