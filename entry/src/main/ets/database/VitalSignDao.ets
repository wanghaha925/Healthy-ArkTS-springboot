import { apiClient } from '../common/utils/ApiClient';

export class VitalSign {
  id?: number;
  user_id: number;
  systolic?: number;
  diastolic?: number;
  respiratory_rate?: number;
  heart_rate?: number;
  sample_time: string;

  constructor(id: number, user_id: number, systolic: number, diastolic: number, respiratory_rate: number,
    heart_rate: number, sample_time: string) {
    this.id = id;
    this.user_id = user_id;
    this.systolic = systolic;
    this.diastolic = diastolic;
    this.respiratory_rate = respiratory_rate;
    this.heart_rate = heart_rate;
    this.sample_time = sample_time;
  }
}

class VitalSignDao {
  findRecentByUserId(user_id: number, limit: number = 10): Promise<Array<VitalSign>> {
    return apiClient.get<Array<VitalSign>>(`/vital-signs/user/${user_id}?limit=${limit}`);
  }

  async insert(vitalSign: VitalSign): Promise<number> {
    const created = await apiClient.post<VitalSign>('/vital-signs', vitalSign as object);
    return created.id ?? 0;
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/vital-signs/${id}`);
  }
}

export const vitalSignDao = new VitalSignDao();
