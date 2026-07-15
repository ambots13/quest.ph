import { IsString, IsNotEmpty } from 'class-validator';

export class CreatePaymentDetailsDto {
  @IsString()
  @IsNotEmpty()
  bankCode: string;

  @IsString()
  @IsNotEmpty()
  accountNumber: string;

  @IsString()
  @IsNotEmpty()
  holderName: string;
}
