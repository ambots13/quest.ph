import { Controller, Get, Param, UseGuards, Request } from '@nestjs/common';
import { ProjectsService } from './projects.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('projects')
export class ProjectsController {
  constructor(private readonly projectsService: ProjectsService) {}

  @UseGuards(JwtAuthGuard)
  @Get('my-projects')
  async getMyProjects(@Request() req) {
    return this.projectsService.getFreelancerProjects(req.user.uid);
  }

  @UseGuards(JwtAuthGuard)
  @Get('user/:userId/completed')
  async getCompletedProjects(@Param('userId') userId: string) {
    return this.projectsService.getCompletedProjects(userId);
  }
}
