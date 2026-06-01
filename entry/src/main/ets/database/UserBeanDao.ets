import { apiClient } from '../common/utils/ApiClient';

export class User {
  id?: number;
  username: string;
  password?: string;
  phone: string;
  create_time: string;

  constructor(id: number, username: string, password: string, phone: string, create_time: string) {
    this.id = id;
    this.username = username;
    this.password = password;
    this.phone = phone;
    this.create_time = create_time;
  }
}

class UserDao {
  createTable(): Promise<void> {
    return Promise.resolve();
  }

  async insert(user: User): Promise<number> {
    const created = await apiClient.post<User>('/users', user as object);
    return created.id ?? 0;
  }

  update(id: number, patch: Partial<User>): Promise<User> {
    return apiClient.put<User>(`/users/${id}`, patch as object);
  }

  findByPhone(phone: string): Promise<User | undefined> {
    return apiClient.get<User | undefined>(`/users/phone/${encodeURIComponent(phone)}`);
  }

  findByUsername(username: string): Promise<User | undefined> {
    return apiClient.get<User | undefined>(`/users/username/${encodeURIComponent(username)}`);
  }

  findById(id: number): Promise<User> {
    return apiClient.get<User>(`/users/${id}`);
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/users/${id}`);
  }

  findAll(): Promise<Array<User>> {
    return apiClient.get<Array<User>>('/users');
  }
}

export const userDao = new UserDao();
