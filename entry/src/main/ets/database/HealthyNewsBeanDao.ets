import { apiClient } from '../common/utils/ApiClient';

export class HealthyNews {
  id?: number;
  title?: string;
  content?: string;
  image_source?: string;
  reporter?: string;
  create_time?: string;

  constructor(id: number, title: string, content: string, image_source: string, reporter: string, create_time: string) {
    this.id = id;
    this.title = title;
    this.content = content;
    this.image_source = image_source;
    this.reporter = reporter;
    this.create_time = create_time;
  }
}

class HealthyNewsDao {
  createTable(): Promise<void> {
    return Promise.resolve();
  }

  async insert(healthy_news: HealthyNews): Promise<number> {
    const created = await apiClient.post<HealthyNews>('/healthy-news', healthy_news as object);
    return created.id ?? 0;
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/healthy-news/${id}`);
  }

  findAll(): Promise<Array<HealthyNews>> {
    return apiClient.get<Array<HealthyNews>>('/healthy-news');
  }
}

export const healthyNewsDao = new HealthyNewsDao();
