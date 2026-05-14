import http from '@ohos.net.http';
import ApiConfig from './ApiConfig';

type HttpMethod = 'GET' | 'POST' | 'DELETE';

class ApiClient {
  private toRequestMethod(method: HttpMethod): http.RequestMethod {
    if (method === 'POST') {
      return http.RequestMethod.POST;
    }
    if (method === 'DELETE') {
      return http.RequestMethod.DELETE;
    }
    return http.RequestMethod.GET;
  }

  private async request<T>(path: string, method: HttpMethod, body?: object): Promise<T> {
    const client = http.createHttp();
    const url = `${ApiConfig.BASE_URL}${path}`;

    try {
      const response: http.HttpResponse = await client.request(url, {
        method: this.toRequestMethod(method),
        header: {
          'Content-Type': 'application/json'
        },
        connectTimeout: 15000,
        readTimeout: 15000,
        extraData: body ? JSON.stringify(body) : '',
        expectDataType: http.HttpDataType.STRING
      });

      const status: number = Number(response.responseCode);
      const payload: string = `${response.result ?? ''}`;

      if (status < 200 || status >= 300) {
        throw new Error(`HTTP ${status}: ${payload}`);
      }

      if (!payload) {
        return undefined as T;
      }

      const parsed: Object = JSON.parse(payload) as Object;
      return parsed as T;
    } finally {
      client.destroy();
    }
  }

  get<T>(path: string): Promise<T> {
    return this.request<T>(path, 'GET');
  }

  post<T>(path: string, body: object): Promise<T> {
    return this.request<T>(path, 'POST', body);
  }

  delete(path: string): Promise<void> {
    return this.request<void>(path, 'DELETE');
  }
}

export const apiClient = new ApiClient();
