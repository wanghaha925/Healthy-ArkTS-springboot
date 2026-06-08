import { apiClient } from '../common/utils/ApiClient';

export class DietAdvice {
  id: number;
  title: string;
  content: string;
  tag: string; // 分类：核心 / 习惯 / 警告 / 营养 / 推荐
  color: string; // 标签颜色 hex，例如 #4CAF50
  emoji: string; // 卡片左侧 emoji 头

  constructor(id: number, title: string, content: string, tag: string, color: string, emoji: string) {
    this.id = id;
    this.title = title;
    this.content = content;
    this.tag = tag;
    this.color = color;
    this.emoji = emoji;
  }
}

export interface DietStat {
  tag: string;
  cnt: number;
}

class DietAdviceDao {
  createTable(): Promise<void> {
    return Promise.resolve();
  }

  async insert(advice: DietAdvice): Promise<number> {
    const created = await apiClient.post<DietAdvice>('/diet-advice', advice as object);
    return created.id ?? 0;
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/diet-advice/${id}`);
  }

  findAll(): Promise<Array<DietAdvice>> {
    return apiClient.get<Array<DietAdvice>>('/diet-advice');
  }

  search(keyword: string): Promise<Array<DietAdvice>> {
    return apiClient.get<Array<DietAdvice>>('/diet-advice/search?keyword=' + encodeURIComponent(keyword));
  }

  stats(): Promise<Array<DietStat>> {
    return apiClient.get<Array<DietStat>>('/diet-advice/stats');
  }
}

export const dietAdviceDao = new DietAdviceDao();
