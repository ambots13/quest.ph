import { IsNumber, IsNotEmpty } from 'class-validator';

export class MakeOfferDto {
  @IsNumber()
  @IsNotEmpty()
  amount: number;
}
