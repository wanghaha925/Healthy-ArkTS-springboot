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
}

export const aiChatDao = new AiChatDao();

