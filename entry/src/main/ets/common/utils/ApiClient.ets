import http from '@ohos.net.http';
import ApiConfig from './ApiConfig';

type HttpMethod = 'GET' | 'POST' | 'DELETE';

class ApiClient {
  private normalizeError(error: Object, url: string): Error {
    const e = error as Record<string, Object>;
    const code = e?.['code'];
    const message = e?.['message'];
    const data = e?.['data'];
    const codeText = code !== undefined ? `code=${code}` : '';
    const messageText = typeof message === 'string' ? message : '';
    const dataText = data !== undefined ? `${data}` : '';
    const detail = [codeText, messageText, dataText].filter((item: string) => item.length > 0).join(', ');
    return new Error(detail ? `${detail} @ ${url}` : `request failed @ ${url}`);
  }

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
        connectTimeout: 30000,
        readTimeout: 60000,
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
    } catch (error) {
      throw this.normalizeError(error as Object, url);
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
