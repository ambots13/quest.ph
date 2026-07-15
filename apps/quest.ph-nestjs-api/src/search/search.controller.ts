import { Controller, Get, Query } from '@nestjs/common';
import { SearchService } from './search.service';

@Controller('search')
export class SearchController {
  constructor(private readonly searchService: SearchService) {}

  @Get()
  async search(@Query('q') query: string, @Query('category') category?: string, @Query('filters') filters?: string) {
    const filtersArray = filters ? filters.split(',') : [];
    return this.searchService.search(query, category, filtersArray);
  }
}
