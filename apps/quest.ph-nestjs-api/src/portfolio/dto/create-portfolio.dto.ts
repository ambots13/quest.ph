import { IsString, IsNotEmpty, IsOptional, IsUrl } from 'class-validator';

export class CreatePortfolioDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  @IsOptional()
  description?: string;

  @IsString()
  @IsOptional()
  imageUrl?: string; // URL to the uploaded image in GCS

  @IsString()
  @IsOptional()
  @IsUrl({ require_tld: false }) // Allow for localhost or custom domains
  link?: string; // External link to the project
}
