import { apiClient } from '../common/utils/ApiClient';
import { DietAdvice } from './DietAdviceDao';

interface FavoriteRequest {
  userId: number;
  adviceId: number;
}

class DietFavoriteDao {
  // 某用户收藏的建议详情列表（后端两表关联返回）
  findFavorites(userId: number): Promise<Array<DietAdvice>> {
    return apiClient.get<Array<DietAdvice>>(`/diet-favorite/user/${userId}`);
  }

  // 某用户收藏的 advice_id 集合（用于标记是否已收藏）
  favoriteIds(userId: number): Promise<Array<number>> {
    return apiClient.get<Array<number>>(`/diet-favorite/user/${userId}/ids`);
  }

  // 新增收藏
  add(userId: number, adviceId: number): Promise<void> {
    const req: FavoriteRequest = { userId, adviceId };
    return apiClient.post<void>('/diet-favorite', req as object);
  }

  // 取消收藏
  remove(userId: number, adviceId: number): Promise<void> {
    return apiClient.delete(`/diet-favorite/user/${userId}/advice/${adviceId}`);
  }
}

export const dietFavoriteDao = new DietFavoriteDao();
