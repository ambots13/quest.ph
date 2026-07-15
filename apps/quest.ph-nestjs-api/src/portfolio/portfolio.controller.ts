import { Controller, Get, Post, Body, Put, Param, Delete, UseGuards, Request, HttpException, HttpStatus } from '@nestjs/common';
import { PortfolioService } from './portfolio.service';
import { CreatePortfolioDto } from './dto/create-portfolio.dto';
import { UpdatePortfolioDto } from './dto/update-portfolio.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ProfilesService } from '../profiles/profiles.service'; // Import ProfilesService

@Controller('profiles/portfolio')
export class PortfolioController {
  constructor(
    private readonly portfolioService: PortfolioService,
    private readonly profilesService: ProfilesService, // Inject ProfilesService
  ) {}

  @UseGuards(JwtAuthGuard)
  @Post()
  async create(@Request() req, @Body() createPortfolioDto: CreatePortfolioDto) {
    const userId = req.user.uid;
    try {
      return await this.portfolioService.create(userId, createPortfolioDto);
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @UseGuards(JwtAuthGuard)
  @Get()
  async findAll(@Request() req) {
    const userId = req.user.uid;
    try {
      return await this.portfolioService.findAll(userId);
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @Get('user/:userId') // Public endpoint to get portfolio items for a specific user
  async findAllByUserId(@Param('userId') userId: string) {
    try {
      return await this.portfolioService.findAll(userId);
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @UseGuards(JwtAuthGuard)
  @Get(':id')
  async findOne(@Request() req, @Param('id') id: string) {
    const userId = req.user.uid;
    try {
      return await this.portfolioService.findOne(userId, id);
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @UseGuards(JwtAuthGuard)
  @Put(':id')
  async update(@Request() req, @Param('id') id: string, @Body() updatePortfolioDto: UpdatePortfolioDto) {
    const userId = req.user.uid;
    try {
      return await this.portfolioService.update(userId, id, updatePortfolioDto);
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @UseGuards(JwtAuthGuard)
  @Delete(':id')
  async remove(@Request() req, @Param('id') id: string) {
    const userId = req.user.uid;
    try {
      return await this.portfolioService.remove(userId, id);
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  // Endpoint to generate a signed URL for portfolio image upload
  @UseGuards(JwtAuthGuard)
  @Post('generate-upload-url')
  async generateUploadUrl(@Request() req, @Body() body: { fileName: string }) {
    if (!body.fileName) {
      throw new HttpException('fileName is required', HttpStatus.BAD_REQUEST);
    }
    const userId = req.user.uid;
    // We'll store portfolio images under 'users/{userId}/portfolio/{fileName}'
    const filePath = `users/${userId}/portfolio/${body.fileName}`;
    const signedUrl = await this.profilesService.generateUploadUrl(userId, filePath);
    const publicUrl = this.profilesService.getPublicUrl(userId, filePath);
    return { signedUrl, publicUrl };
  }
}
