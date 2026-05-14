import { apiClient } from '../common/utils/ApiClient';

export class Sport {
  id?: number;
  user_id?: number;
  calorie: string;
  average_heartbeat?: string;
  create_time: string;

  constructor(id: number, user_id: number, calorie: string, average_heartbeat: string, create_time: string) {
    this.id = id;
    this.user_id = user_id;
    this.calorie = calorie;
    this.average_heartbeat = average_heartbeat;
    this.create_time = create_time;
  }
}

class SportDao {
  createTable(): Promise<void> {
    return Promise.resolve();
  }

  async insert(sport: Sport): Promise<number> {
    const created = await apiClient.post<Sport>('/sports', sport as object);
    return created.id ?? 0;
  }

  findByUserId(user_id: number): Promise<Sport | undefined> {
    return apiClient.get<Sport | undefined>(`/sports/user/${user_id}`);
  }

  findById(id: number): Promise<Sport> {
    return apiClient.get<Sport>(`/sports/${id}`);
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/sports/${id}`);
  }

  findAll(): Promise<Array<Sport>> {
    return apiClient.get<Array<Sport>>('/sports');
  }
}

export const sportDao = new SportDao();
