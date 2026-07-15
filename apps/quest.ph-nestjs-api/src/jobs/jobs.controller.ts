import { Controller, Post, Get, Put, Delete, Body, Param, UseGuards, Request, UsePipes, ValidationPipe, HttpException, HttpStatus, Query } from '@nestjs/common';
import { JobsService } from './jobs.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CreateJobDto } from './dto/create-job.dto';
import { UpdateJobDto } from './dto/update-job.dto';

@Controller('jobs')
@UsePipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true }))
export class JobsController {
  constructor(private readonly jobsService: JobsService) {}

  @UseGuards(JwtAuthGuard)
  @Post()
  async create(@Body() createJobDto: CreateJobDto, @Request() req) {
    return this.jobsService.createJob({ ...createJobDto, postedBy: req.user.uid });
  }

  @Get()
  async findAll(@Query('postedBy') postedBy?: string) {
    return this.jobsService.findAllJobs(postedBy);
  }

  @UseGuards(JwtAuthGuard)
  @Get('applied')
  async getAppliedJobs(@Request() req) {
    return this.jobsService.getAppliedJobs(req.user.uid);
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    return this.jobsService.findJobById(id);
  }

  @UseGuards(JwtAuthGuard)
  @Get('count/client/:clientId')
  async countClientProjects(@Param('clientId') clientId: string) {
    return this.jobsService.countClientProjects(clientId);
  }

  @UseGuards(JwtAuthGuard)
  @Get('count/client/:clientId/posted')
  async countClientJobs(@Param('clientId') clientId: string) {
    return this.jobsService.countClientJobs(clientId);
  }

  @UseGuards(JwtAuthGuard)
  @Get('count/freelancer/:freelancerId')
  async countFreelancerProjects(@Param('freelancerId') freelancerId: string) {
    return this.jobsService.countFreelancerProjects(freelancerId);
  }

  @UseGuards(JwtAuthGuard)
  @Post(':id/apply')
  async apply(@Param('id') id: string, @Request() req) {
    return this.jobsService.applyForJob(id, req.user.uid);
  }

  @UseGuards(JwtAuthGuard)
  @Put(':id')
  async update(@Param('id') id: string, @Body() updateJobDto: UpdateJobDto, @Request() req) {
    // Ensure only the job poster can update
    const job = await this.jobsService.findJobById(id);
    if (job.postedBy !== req.user.uid) {
      throw new HttpException('Unauthorized', HttpStatus.UNAUTHORIZED);
    }
    return this.jobsService.updateJob(id, updateJobDto);
  }

  @UseGuards(JwtAuthGuard)
  @Post(':jobId/accept-applicant/:applicantId')
  async acceptApplicant(
    @Param('jobId') jobId: string,
    @Param('applicantId') applicantId: string,
    @Request() req,
  ) {
    // Ensure only the job poster can accept
    const job = await this.jobsService.findJobById(jobId);
    if (job.postedBy !== req.user.uid) {
      throw new HttpException('Unauthorized', HttpStatus.UNAUTHORIZED);
    }
    return this.jobsService.acceptApplicant(jobId, applicantId);
  }

  @UseGuards(JwtAuthGuard)
  @Delete(':jobId/applications/:userId')
  async cancelApplication(@Param('jobId') jobId: string, @Param('userId') userId: string, @Request() req) {
    if (req.user.uid !== userId) {
      throw new HttpException('Unauthorized', HttpStatus.UNAUTHORIZED);
    }
    await this.jobsService.cancelApplication(jobId, userId);
    return { message: 'Application cancelled successfully' };
  }

  @UseGuards(JwtAuthGuard)
  @Delete(':id')
  async remove(@Param('id') id: string, @Request() req) {
    // Ensure only the job poster can delete
    const job = await this.jobsService.findJobById(id);
    if (job.postedBy !== req.user.uid) {
      throw new HttpException('Unauthorized', HttpStatus.UNAUTHORIZED);
    }
    await this.jobsService.deleteJob(id);
    return { message: 'Job deleted successfully' };
  }
}
