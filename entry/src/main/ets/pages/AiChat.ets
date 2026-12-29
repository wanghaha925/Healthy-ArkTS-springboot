import { router } from '@kit.ArkUI';
import { aiChatDao, AiChatMessage, AiCitation } from '../database/AiChatDao';

class ChatMessageSource implements IDataSource {
  private items: AiChatMessage[] = [];
  private listeners: DataChangeListener[] = [];

  totalCount(): number {
    return this.items.length;
  }

  getData(index: number): AiChatMessage {
    return this.items[index];
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (!this.listeners.includes(listener)) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index = this.listeners.indexOf(listener);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  replaceAll(items: AiChatMessage[]): void {
    this.items = items;
    this.listeners.forEach((listener: DataChangeListener) => listener.onDataReloaded());
  }
}

@Entry
@Component
export default struct AiChat {
  private messages: ChatMessageSource = new ChatMessageSource();
  @State inputText: string = '';
  @State loading: boolean = false;
  @State errorText: string = '';
  @State sessionId: number = 0;

  async aboutToAppear(): Promise<void> {
    const currentUserId = AppStorage.get<number>('userId') ?? 1;
    const sessionUserId = AppStorage.get<number>('aiSessionUserId') ?? 0;
    if (sessionUserId !== currentUserId) {
      this.sessionId = 0;
      this.messages.replaceAll([]);
      AppStorage.setOrCreate<number>('aiSessionId', 0);
      AppStorage.setOrCreate<number>('aiSessionUserId', currentUserId);
    } else {
      const cached = AppStorage.get<number>('aiSessionId') ?? 0;
      this.sessionId = cached;
      if (this.sessionId > 0) {
        await this.loadHistory();
      }
    }

    const params = router.getParams() as Record<string, Object> | undefined;
    const presetPrompt = params?.['presetPrompt'] as string | undefined;
    const autoSend = params?.['autoSend'] as boolean | undefined;
    if (presetPrompt && presetPrompt.length > 0) {
      this.inputText = presetPrompt;
      if (autoSend === true) {
        await this.send();
      }
    }
  }

  private async loadHistory(): Promise<void> {
    try {
      this.messages.replaceAll(await aiChatDao.findSessionMessages(this.sessionId));
      this.errorText = '';
    } catch (error) {
      this.errorText = '会话历史加载失败';
      console.error('load ai history failed', JSON.stringify(error));
    }
  }

  private async send(): Promise<void> {
    const content = this.inputText.trim();
    if (!content || this.loading) {
      return;
    }
    this.loading = true;
    this.errorText = '';

    try {
      const userId = AppStorage.get<number>('userId') ?? 1;
      const res = await aiChatDao.sendMessage({
        session_id: this.sessionId > 0 ? this.sessionId : undefined,
        user_id: userId,
        message: content
      });
      this.inputText = '';
      this.sessionId = res.session_id;
      AppStorage.setOrCreate<number>('aiSessionId', this.sessionId);
      AppStorage.setOrCreate<number>('aiSessionUserId', userId);
      await this.loadHistory();
    } catch (error) {
      const errMsg = `${error ?? ''}`;
      if (errMsg.includes('session does not belong to current user') || errMsg.includes('session not found')) {
        this.sessionId = 0;
        AppStorage.setOrCreate<number>('aiSessionId', 0);
        this.errorText = '会话已失效，已重置，请重新发送';
      } else if (errMsg.includes('code=2300028') || errMsg.toLowerCase().includes('timeout')) {
        this.errorText = '响应较慢，正在同步结果...';
        // 后端可能已成功入库，延迟后拉取一次历史进行补偿
        this.syncHistoryAfterTimeout();
      } else {
        const normalized = errMsg.replace('Error: ', '').trim();
        this.errorText = normalized
          ? `发送失败：${normalized}`
          : '发送失败：网络请求异常，请检查设备与后端连通性';
      }
      console.error(`send ai message failed: ${errMsg}`);
    } finally {
      this.loading = false;
    }
  }

  private syncHistoryAfterTimeout(): void {
    const delayMs = 3000;
    setTimeout(async () => {
      try {
        if (this.sessionId > 0) {
          await this.loadHistory();
          if (this.errorText === '响应较慢，正在同步结果...') {
            this.errorText = '';
          }
        }
      } catch (_) {
      }
    }, delayMs);
  }

  @Builder
  private bubble(msg: AiChatMessage) {
    Row() {
      Column() {
        Text(msg.role === 'user' ? '我' : 'AI 助手')
          .fontSize(12)
          .fontColor('#888888')
          .width('100%')
          .textAlign(msg.role === 'user' ? TextAlign.End : TextAlign.Start)
        Text(msg.content)
          .fontSize(15)
          .fontColor(msg.role === 'user' ? Color.White : Color.Black)
          .padding(12)
          .backgroundColor(msg.role === 'user' ? '#3f51b5' : '#f3f4f6')
          .borderRadius(8)
        if (msg.role !== 'user' && msg.citations && msg.citations.length > 0) {
          Text(this.citationsText(msg.citations))
            .fontSize(11)
            .fontColor('#666666')
            .margin({ top: 6 })
        }
      }
      .alignItems(msg.role === 'user' ? HorizontalAlign.End : HorizontalAlign.Start)
      .width('100%')
    }
    .justifyContent(msg.role === 'user' ? FlexAlign.End : FlexAlign.Start)
    .width('100%')
    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
  }

  private citationsText(citations: AiCitation[]): string {
    const top = citations.slice(0, 3).map((item: AiCitation) => `${item.source}#${item.id}`);
    return `来源：${top.join('，')}`;
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .fontSize(14)
          .onClick(() => router.back())
        Text('AI 健康助手')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 10 })
      }
      .width('100%')
      .padding(12)

      List() {
        LazyForEach(this.messages, (item: AiChatMessage) => {
          ListItem() {
            this.bubble(item);
          }
        }, (item: AiChatMessage) => `${item.id}`);
        if (this.loading) {
          ListItem() {
            Text('AI 正在思考...')
              .fontSize(13)
              .fontColor('#666666')
              .margin({ top: 10, bottom: 10 });
          }
        }
        if (this.errorText) {
          ListItem() {
            Text(this.errorText)
              .fontSize(13)
              .fontColor('#e53935')
              .margin({ top: 10, bottom: 10 });
          }
        }
      }
      .alignListItem(ListItemAlign.Center)
      .layoutWeight(1)
      .width('100%')

      Row({ space: 8 }) {
        TextInput({ text: this.inputText, placeholder: '请输入你的问题，例如：我最近心率怎么样？' })
          .layoutWeight(1)
          .height(42)
          .onChange((value: string) => {
            this.inputText = value;
          })
        Button(this.loading ? '发送中' : '发送')
          .height(42)
          .enabled(!this.loading)
          .onClick(() => {
            this.send();
          })
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#ffffff')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f7f8fa')
  }
}
