import { IsString, IsEnum, IsDate, ValidateNested, IsOptional, IsArray, IsObject, IsNumber } from 'class-validator';
import { Type } from 'class-transformer';
import { DisputeStatus, OfferDto, ResolutionOutcomeDto } from '../../jobs/dto/job.dto';

export class UpdateDisputeDto {
  @IsEnum(DisputeStatus)
  @IsOptional()
  status?: DisputeStatus;

  @IsDate()
  @IsOptional()
  @Type(() => Date)
  negotiationExpiry?: Date;

  @IsArray()
  @IsOptional()
  @ValidateNested({ each: true })
  @Type(() => OfferDto)
  offers?: OfferDto[];

  @IsObject()
  @IsOptional()
  @ValidateNested()
  @Type(() => ResolutionOutcomeDto)
  resolution?: ResolutionOutcomeDto;

  @IsString()
  @IsOptional()
  adminNotes?: string;

  @IsNumber()
  @IsOptional()
  adminFeePercentage?: number;
}
