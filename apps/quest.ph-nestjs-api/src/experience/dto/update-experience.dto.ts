import { IsString, IsDateString, IsOptional } from 'class-validator';
import { PartialType } from '@nestjs/mapped-types';
import { CreateExperienceDto } from './create-experience.dto';

export class UpdateExperienceDto extends PartialType(CreateExperienceDto) {
  @IsString()
  @IsOptional()
  title?: string;

  @IsString()
  @IsOptional()
  company?: string;

  @IsString()
  @IsOptional()
  location?: string;

  @IsDateString()
  @IsOptional()
  startDate?: string; // ISO 8601 date string

  @IsDateString()
  @IsOptional()
  endDate?: string; // ISO 8601 date string, optional

  @IsString()
  @IsOptional()
  description?: string;
}
