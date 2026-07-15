import { IsString, IsNotEmpty } from 'class-validator';

export class ResolveArbitrationDto {
  @IsString()
  @IsNotEmpty()
  winningPartyId: string;

  @IsString()
  @IsNotEmpty()
  adminNotes: string;
}
