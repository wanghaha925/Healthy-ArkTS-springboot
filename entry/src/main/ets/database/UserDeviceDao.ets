import { apiClient } from '../common/utils/ApiClient';

export class UserDevice {
  id?: number;
  user_id?: number;
  device_name?: string;
  device_brand?: string;
  device_price?: string;
  device_image?: string;
  purchase_time?: string;
  order_no?: string;
  pay_status?: number;
  pay_method?: string;

  constructor(id: number, user_id: number, device_name: string, device_brand: string,
    device_price: string, device_image: string, purchase_time: string,
    order_no: string = '', pay_status: number = 0, pay_method: string = '') {
    this.id = id;
    this.user_id = user_id;
    this.device_name = device_name;
    this.device_brand = device_brand;
    this.device_price = device_price;
    this.device_image = device_image;
    this.purchase_time = purchase_time;
    this.order_no = order_no;
    this.pay_status = pay_status;
    this.pay_method = pay_method;
  }
}

interface PayRequest {
  payMethod: string;
}

class UserDeviceDao {
  findByUserId(user_id: number): Promise<Array<UserDevice>> {
    return apiClient.get<Array<UserDevice>>(`/user-devices/user/${user_id}`);
  }

  findById(id: number): Promise<UserDevice> {
    return apiClient.get<UserDevice>(`/user-devices/${id}`);
  }

  async insert(device: UserDevice): Promise<number> {
    const created = await apiClient.post<UserDevice>('/user-devices', device as object);
    return created.id ?? 0;
  }

  async confirmPay(id: number, payMethod: string): Promise<UserDevice> {
    const req: PayRequest = { payMethod };
    return apiClient.put<UserDevice>(`/user-devices/${id}/pay`, req as object);
  }

  delete(id: number): Promise<void> {
    return apiClient.delete(`/user-devices/${id}`);
  }
}

export const userDeviceDao = new UserDeviceDao();
