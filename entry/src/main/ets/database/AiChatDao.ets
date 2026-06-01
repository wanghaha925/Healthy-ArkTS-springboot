import { apiClient } from '../common/utils/ApiClient';

export interface AiChatRequest {
  session_id?: number;
  user_id: number;
  message: string;
}

export interface AiCitation {
  source: string;
  id: number;
  time: string;
}

export interface AiChatResponse {
  session_id: number;
  answer: string;
  citations: AiCitation[];
}

export interface AiChatMessage {
  id: number;
  session_id: number;
  role: string;
  content: string;
  citations: AiCitation[];
  create_time: string;
}

class AiChatDao {
  sendMessage(payload: AiChatRequest): Promise<AiChatResponse> {
    return apiClient.post<AiChatResponse>('/ai/chat', payload as object);
  }

  findSessionMessages(sessionId: number): Promise<AiChatMessage[]> {
    return apiClient.get<AiChatMessage[]>(`/ai/chat/session/${sessionId}`);
  }

  async explain(adviceTitle: string, adviceContent: string): Promise<string> {
    const userId = AppStorage.get<number>('userId') ?? 1;
    const prompt =
      `请基于《中国居民膳食指南》解释为什么"${adviceTitle}"很重要：\n` +
      `建议内容：${adviceContent}\n` +
      `要求：1) 100-150 字 2) 通俗易懂 3) 至少 1 条具体可执行的小建议`;
    const res = await this.sendMessage({ user_id: userId, message: prompt });
    return res.answer;
  }
}

export const aiChatDao = new AiChatDao();

