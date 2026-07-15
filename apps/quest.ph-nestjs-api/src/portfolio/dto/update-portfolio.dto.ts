import { PartialType } from '@nestjs/mapped-types';
import { CreatePortfolioDto } from './create-portfolio.dto';
import { IsString, IsOptional, IsUrl } from 'class-validator';

export class UpdatePortfolioDto extends PartialType(CreatePortfolioDto) {
  @IsString()
  @IsOptional()
  title?: string;

  @IsString()
  @IsOptional()
  description?: string;

  @IsString()
  @IsOptional()
  imageUrl?: string;

  @IsString()
  @IsOptional()
  @IsUrl({ require_tld: false })
  link?: string;
}
