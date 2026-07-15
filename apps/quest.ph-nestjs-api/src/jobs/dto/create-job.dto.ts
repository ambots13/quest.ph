import { IsString, IsNumber, IsArray, IsNotEmpty, IsOptional, IsBoolean } from 'class-validator';

export class CreateJobDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  @IsNotEmpty()
  description: string;

  @IsString()
  @IsNotEmpty()
  category: string;

  @IsNumber()
  budget: number;

  @IsString()
  @IsNotEmpty()
  currency: string;

  @IsString()
  @IsNotEmpty()
  timeline: string;

  @IsArray()
  @IsNotEmpty()
  @IsString({ each: true })
  requiredSkills: string[];

  @IsOptional()
  @IsString()
  acceptedFreelancerId?: string;

  @IsOptional()
  @IsBoolean()
  completedByClient?: boolean = false;

  @IsOptional()
  @IsBoolean()
  completedByFreelancer?: boolean = false;
}
