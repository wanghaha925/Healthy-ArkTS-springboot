import http from '@ohos.net.http';
import ApiConfig from './ApiConfig';

type HttpMethod = 'GET' | 'POST' | 'DELETE' | 'PUT';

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
    if (method === 'PUT') {
      return http.RequestMethod.PUT;
    }
    return http.RequestMethod.GET;
  }

  private async request<T>(path: string, method: HttpMethod, body?: object): Promise<T> {
    const client = http.createHttp();
    const url = `${ApiConfig.BASE_URL}${path}`;

    try {
      const hasBody = body !== undefined && body !== null;
      const header: Record<string, string> = {};
      if (hasBody) {
        header['Content-Type'] = 'application/json';
      }
      const options: http.HttpRequestOptions = {
        method: this.toRequestMethod(method),
        header: header,
        connectTimeout: 30000,
        readTimeout: 60000,
        expectDataType: http.HttpDataType.STRING
      };
      if (hasBody) {
        options.extraData = JSON.stringify(body);
      }
      const response: http.HttpResponse = await client.request(url, options);

      const status: number = Number(response.responseCode);
      const payload: string = `${response.result ?? ''}`;

      if (status < 200 || status >= 300) {
        throw new Error(`HTTP ${status}: ${payload}`);
      }

      const trimmed = payload.trim();
      if (!trimmed || trimmed === 'undefined' || trimmed === 'null') {
        return undefined as T;
      }

      const parsed: Object = JSON.parse(trimmed) as Object;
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

  put<T>(path: string, body: object): Promise<T> {
    return this.request<T>(path, 'PUT', body);
  }

  delete(path: string): Promise<void> {
    return this.request<void>(path, 'DELETE');
  }
}

export const apiClient = new ApiClient();
