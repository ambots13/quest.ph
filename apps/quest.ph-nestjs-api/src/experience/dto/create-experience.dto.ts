import { IsString, IsNotEmpty, IsDateString, IsOptional } from 'class-validator';

export class CreateExperienceDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  @IsNotEmpty()
  company: string;

  @IsString()
  @IsNotEmpty()
  location: string;

  @IsDateString()
  @IsNotEmpty()
  startDate: string; // ISO 8601 date string

  @IsDateString()
  @IsOptional()
  endDate?: string; // ISO 8601 date string, optional

  @IsString()
  @IsOptional()
  description?: string;
}
