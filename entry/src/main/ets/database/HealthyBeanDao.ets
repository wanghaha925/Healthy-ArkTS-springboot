import { apiClient } from '../common/utils/ApiClient';

export class Healthy {
  id?: number;
  user_id: number;
  heart_rate?: string;
  max_rate: string;
  state_rate: string;
  lactic_acid_valve_heart_rate: string;
  sleep_time: string;
  blood_pressure: string;
  create_time: string;

  constructor(id: number, user_id: number, heart_rate: string, max_rate: string, state_rate: string,
    lactic_acid_valve_heart_rate: string, sleep_time: string, blood_pressure: string, create_time: string) {
    this.id = id;
    this.user_id = user_id;
    this.heart_rate = heart_rate;
    this.max_rate = max_rate;
    this.state_rate = state_rate;
    this.lactic_acid_valve_heart_rate = lactic_acid_valve_heart_rate;
    this.sleep_time = sleep_time;
    this.blood_pressure = blood_pressure;
    this.create_time = create_time;
  }
}

class HealthyBeanDao {
  createTable(): Promise<void> {
    return Promise.resolve();
  }

  async insert(healthy: Healthy): Promise<number> {
    const created = await apiClient.post<Healthy>('/healthy', healthy as object);
    return created.id ?? 0;
  }

  findByUserId(user_id: number): Promise<Healthy | undefined> {
    return apiClient.get<Healthy | undefined>(`/healthy/user/${user_id}`);
  }

  findById(id: number): Promise<Healthy> {
    return apiClient.get<Healthy>(`/healthy/${id}`);
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/healthy/${id}`);
  }

  findAll(): Promise<Array<Healthy>> {
    return apiClient.get<Array<Healthy>>('/healthy');
  }
}

export const healthyDao = new HealthyBeanDao();
