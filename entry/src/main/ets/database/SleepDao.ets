import { apiClient } from '../common/utils/ApiClient';

export class Sleep {
  id?: number;
  user_id: number;
  duration_minutes: number;
  record_time?: string;

  constructor(user_id: number, duration_minutes: number, record_time: string = '') {
    this.user_id = user_id;
    this.duration_minutes = duration_minutes;
    this.record_time = record_time;
  }
}

class SleepDao {
  async insert(sleep: Sleep): Promise<number> {
    const created = await apiClient.post<Sleep>('/sleep', sleep as object);
    return created.id ?? 0;
  }
}

export const sleepDao = new SleepDao();
