import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { UserDevice, userDeviceDao } from '../database/UserDeviceDao'
import ApiConfig from '../common/utils/ApiConfig'

const POLL_INTERVAL_MS: number = 2000
const POLL_MAX_ATTEMPTS: number = 150

@Entry
@Component
struct MyOrders {
  @State items: UserDevice[] = []
  @State isLoading: boolean = true
  @State isPaying: boolean = false
  @State showPayDialog: boolean = false
  @State currentItem: UserDevice | null = null
  @State selectedPayMethod: string = 'wechat'
  @State payStage: string = 'method'
  @State qrUrl: string = ''
  private successTimer: number = -1
  private pollTimer: number = -1
  private pollAttempts: number = 0

  aboutToAppear(): void {
    this.loadList()
  }

  onPageShow(): void {
    this.loadList()
  }

  aboutToDisappear(): void {
    this.clearSuccessTimer()
    this.clearPollTimer()
  }

  async loadList(): Promise<void> {
    this.isLoading = true
    try {
      const userId = AppStorage.get<number>('userId') ?? 1
      this.items = await userDeviceDao.findByUserId(userId)
    } catch (error) {
      console.error('load orders failed', JSON.stringify(error))
      promptAction.showToast({ message: '加载失败，请检查后端服务' })
    } finally {
      this.isLoading = false
    }
  }

  statusText(s: number | undefined): string {
    return s === 1 ? '已支付' : '待支付'
  }

  statusColor(s: number | undefined): string {
    return s === 1 ? '#4CAF50' : '#FF9800'
  }

  payMethodText(m: string | undefined): string {
    if (m === 'alipay') {
      return '支付宝'
    }
    if (m === 'card') {
      return '银行卡'
    }
    if (m === 'wechat') {
      return '微信支付'
    }
    return '--'
  }

  payMethodIcon(m: string | undefined): string {
    if (m === 'alipay') {
      return '🔵'
    }
    if (m === 'card') {
      return '💳'
    }
    if (m === 'wechat') {
      return '💚'
    }
    return '⏳'
  }

  payMethodLabel(): string {
    if (this.selectedPayMethod === 'alipay') {
      return '支付宝'
    }
    if (this.selectedPayMethod === 'card') {
      return '银联 APP'
    }
    return '微信'
  }

  formatTime(raw: string | undefined): string {
    if (!raw) {
      return '--'
    }
    if (raw.length >= 19) {
      return raw.slice(0, 19).replace('T', ' ')
    }
    if (raw.length >= 10) {
      return raw.slice(0, 10)
    }
    return raw
  }

  openPayDialog(item: UserDevice): void {
    if (this.isPaying || (item.id ?? 0) <= 0) {
      return
    }
    this.currentItem = item
    this.selectedPayMethod = 'wechat'
    this.payStage = 'method'
    this.showPayDialog = true
  }

  async generateAndShowQr(): Promise<void> {
    const item = this.currentItem
    if (!item || (item.id ?? 0) <= 0) {
      return
    }
    this.isPaying = true
    try {
      this.qrUrl = `${ApiConfig.BASE_URL}/user-devices/${item.id}/qrcode?t=${Date.now()}`
      this.payStage = 'qrcode'
      this.startPolling()
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('build qr failed', msg)
      promptAction.showToast({ message: `生成支付码失败: ${msg}`, duration: 4000 })
    } finally {
      this.isPaying = false
    }
  }

  private startPolling(): void {
    this.clearPollTimer()
    this.pollAttempts = 0
    this.pollTimer = setInterval(() => this.pollOnce(), POLL_INTERVAL_MS)
  }

  private async pollOnce(): Promise<void> {
    const item = this.currentItem
    this.pollAttempts += 1
    if (this.pollAttempts > POLL_MAX_ATTEMPTS) {
      this.clearPollTimer()
      promptAction.showToast({ message: '订单超时未支付，请重新发起', duration: 4000 })
      this.resetDialog()
      return
    }
    if (!item || (item.id ?? 0) <= 0) {
      return
    }
    try {
      const order: UserDevice = await userDeviceDao.findById(item.id!)
      if (order.pay_status === 1) {
        this.clearPollTimer()
        await this.finishPayment(order.pay_method ?? this.selectedPayMethod)
      }
    } catch (error) {
      console.warn('poll order failed', JSON.stringify(error))
    }
  }

  private clearPollTimer(): void {
    if (this.pollTimer !== -1) {
      clearInterval(this.pollTimer)
      this.pollTimer = -1
    }
  }

  private clearSuccessTimer(): void {
    if (this.successTimer !== -1) {
      clearTimeout(this.successTimer)
      this.successTimer = -1
    }
  }

  async finishPayment(payMethod: string): Promise<void> {
    this.selectedPayMethod = payMethod
    this.payStage = 'success'
    this.successTimer = setTimeout(() => {
      this.resetDialog()
      this.loadList()
    }, 1800)
  }

  cancelScan(): void {
    this.clearPollTimer()
    this.qrUrl = ''
    this.payStage = 'method'
  }

  resetDialog(): void {
    this.clearSuccessTimer()
    this.clearPollTimer()
    this.showPayDialog = false
    this.currentItem = null
    this.payStage = 'method'
    this.qrUrl = ''
  }

  closePayDialog(): void {
    if (this.isPaying) {
      return
    }
    if (this.payStage === 'success') {
      return
    }
    if (this.payStage === 'qrcode') {
      this.cancelScan()
      return
    }
    this.resetDialog()
  }

  dialogTitle(): string {
    if (this.payStage === 'qrcode') {
      if (this.selectedPayMethod === 'alipay') {
        return '支付宝扫码支付'
      }
      if (this.selectedPayMethod === 'card') {
        return '银联扫码支付'
      }
      return '微信扫码支付'
    }
    if (this.payStage === 'success') {
      return '支付完成'
    }
    return '继续支付'
  }

  async cancelOrder(id: number | undefined): Promise<void> {
    if (id === undefined || id <= 0) {
      return
    }
    try {
      const result = await promptAction.showDialog({
        title: '取消订单',
        message: '确定要取消这笔待支付订单吗？',
        buttons: [
          { text: '保留', color: '#666666' },
          { text: '取消订单', color: '#e53935' }
        ]
      })
      if (result.index !== 1) {
        return
      }
      await userDeviceDao.delete(id)
      promptAction.showToast({ message: '已取消订单' })
      await this.loadList()
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('cancel order failed', msg)
      promptAction.showToast({ message: `取消失败: ${msg}`, duration: 5000 })
    }
  }

  @Builder
  PayMethodRow(value: string, label: string, icon: string) {
    Row({ space: 10 }) {
      Text(icon).fontSize(20)
      Text(label).fontSize(15).fontColor('#333').layoutWeight(1)
      Radio({ value: value, group: 'pay-orders' })
        .checked(this.selectedPayMethod === value)
        .onChange((checked: boolean) => {
          if (checked) {
            this.selectedPayMethod = value
          }
        })
    }
    .width('100%')
    .padding(10)
    .backgroundColor(this.selectedPayMethod === value ? '#eef0ff' : '#fafafa')
    .borderRadius(8)
    .onClick(() => {
      this.selectedPayMethod = value
    })
  }

  @Builder
  MethodStage() {
    Row({ space: 12 }) {
      Image($rawfile(this.currentItem?.device_image ?? ''))
        .width(60)
        .height(60)
        .borderRadius(8)
        .backgroundColor('#f0f0f0')
        .objectFit(ImageFit.Cover)
        .alt($r('app.media.startIcon'))

      Column({ space: 4 }) {
        Text(this.currentItem?.device_name ?? '')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#222')
        Text(this.currentItem?.device_brand ?? '')
          .fontSize(12)
          .fontColor('#888')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(this.currentItem?.device_price ?? '')
        .fontSize(18)
        .fontColor('#e53935')
        .fontWeight(FontWeight.Bold)
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#f9f9f9')
    .borderRadius(8)

    Text('选择支付方式')
      .fontSize(14)
      .fontColor('#666')
      .width('100%')

    this.PayMethodRow('wechat', '微信支付', '💚')
    this.PayMethodRow('alipay', '支付宝', '🔵')
    this.PayMethodRow('card', '银行卡', '💳')

    Row({ space: 10 }) {
      Button('取消')
        .layoutWeight(1)
        .height(44)
        .fontSize(15)
        .backgroundColor('#f0f0f0')
        .fontColor('#333')
        .enabled(!this.isPaying)
        .onClick(() => this.closePayDialog())

      Button(this.isPaying ? '生成中...' : '下一步：生成支付码')
        .layoutWeight(1)
        .height(44)
        .fontSize(15)
        .backgroundColor('#3f51b5')
        .fontColor(Color.White)
        .enabled(!this.isPaying)
        .onClick(() => this.generateAndShowQr())
    }
    .width('100%')
  }

  @Builder
  QrCodeStage() {
    Text(`请使用${this.payMethodLabel()}/相机扫一扫`)
      .fontSize(13)
      .fontColor('#666')
      .width('100%')
      .textAlign(TextAlign.Center)

    Column() {
      if (this.qrUrl.length > 0) {
        Image(this.qrUrl)
          .width(200)
          .height(200)
          .objectFit(ImageFit.Contain)
          .alt($r('app.media.startIcon'))
      } else {
        Text('生成二维码中...').fontSize(12).fontColor('#999')
      }
    }
    .width(212)
    .height(212)
    .padding(6)
    .backgroundColor('#ffffff')
    .border({ width: 1, color: '#dddddd' })
    .justifyContent(FlexAlign.Center)

    Text(this.currentItem?.device_price ?? '')
      .fontSize(26)
      .fontWeight(FontWeight.Bold)
      .fontColor('#e53935')

    Row({ space: 6 }) {
      Text('等待扫码支付')
        .fontSize(12)
        .fontColor('#666')
      LoadingProgress()
        .width(14)
        .height(14)
        .color('#3f51b5')
    }
    .justifyContent(FlexAlign.Center)

    Text('真机扫码后浏览器会显示「支付成功」，本页会自动跳转')
      .fontSize(11)
      .fontColor('#999')
      .width('100%')
      .textAlign(TextAlign.Center)

    Button('取消支付')
      .width('100%')
      .height(40)
      .fontSize(14)
      .backgroundColor('#f0f0f0')
      .fontColor('#666')
      .onClick(() => this.cancelScan())
  }

  @Builder
  SuccessStage() {
    Column({ space: 14 }) {
      Text('✓')
        .fontSize(48)
        .fontColor('#4CAF50')
        .width(80)
        .height(80)
        .borderRadius(40)
        .backgroundColor('#e8f5e9')
        .textAlign(TextAlign.Center)

      Text('支付成功')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#4CAF50')

      Text(this.currentItem?.device_price ?? '')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333')

      Text('订单已完成')
        .fontSize(12)
        .fontColor('#999')
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  PaymentDialog() {
    Column() {
      Column({ space: 14 }) {
        Row() {
          Text(this.dialogTitle())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
          Blank()
          if (this.payStage !== 'success') {
            Text('✕')
              .fontSize(20)
              .fontColor('#999')
              .onClick(() => this.closePayDialog())
          }
        }
        .width('100%')

        Divider().color('#eee').height(1)

        if (this.payStage === 'method') {
          this.MethodStage()
        } else if (this.payStage === 'qrcode') {
          this.QrCodeStage()
        } else if (this.payStage === 'success') {
          this.SuccessStage()
        }
      }
      .width('85%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(20)
      .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)', offsetY: 10 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  orderCard(item: UserDevice) {
    Column({ space: 10 }) {
      Row() {
        Text(`订单号 ${item.order_no ?? '--'}`)
          .fontSize(12)
          .fontColor('#888')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.statusText(item.pay_status))
          .fontSize(13)
          .fontColor(this.statusColor(item.pay_status))
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')

      Divider().color('#eee').height(1)

      Row({ space: 12 }) {
        Image($rawfile(item.device_image ?? ''))
          .width(60)
          .height(60)
          .borderRadius(8)
          .backgroundColor('#f0f0f0')
          .objectFit(ImageFit.Cover)
          .alt($r('app.media.startIcon'))

        Column({ space: 4 }) {
          Text(item.device_name ?? '--')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#222')
          Text(item.device_brand ?? '--')
            .fontSize(12)
            .fontColor('#888')
          Row({ space: 6 }) {
            Text(this.payMethodIcon(item.pay_method))
              .fontSize(13)
            Text(this.payMethodText(item.pay_method))
              .fontSize(12)
              .fontColor('#666')
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text(item.device_price ?? '')
          .fontSize(17)
          .fontColor('#e53935')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')

      Row() {
        Text(`下单时间 ${this.formatTime(item.purchase_time)}`)
          .fontSize(11)
          .fontColor('#aaa')
          .layoutWeight(1)

        if (item.pay_status !== 1) {
          Button('取消订单')
            .height(32)
            .fontSize(12)
            .backgroundColor('#ffffff')
            .fontColor('#999')
            .borderRadius(16)
            .border({ width: 1, color: '#dddddd' })
            .margin({ right: 8 })
            .onClick(() => this.cancelOrder(item.id))

          Button('立即支付')
            .height(32)
            .fontSize(12)
            .backgroundColor('#FF9800')
            .fontColor(Color.White)
            .borderRadius(16)
            .enabled(!this.isPaying)
            .onClick(() => this.openPayDialog(item))
        } else {
          Text('交易已完成')
            .fontSize(12)
            .fontColor('#bbbbbb')
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(10)
  }

  build() {
    Stack() {
      Column() {
        NavBar({ title: '我的订单' })

        if (this.isLoading) {
          Column() {
            Text('加载中...').fontSize(14).fontColor('#999')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.items.length === 0) {
          Column({ space: 16 }) {
            Text('还没有任何订单').fontSize(15).fontColor('#999')
            Button('去商城逛逛')
              .height(40)
              .fontSize(14)
              .backgroundColor('#3f51b5')
              .fontColor(Color.White)
              .onClick(() => router.pushUrl({ url: 'pages/DeviceStore' }))
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 10 }) {
            ForEach(this.items, (item: UserDevice) => {
              ListItem() {
                this.orderCard(item)
              }
            }, (item: UserDevice) => `${item.id}`)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 12, right: 12, top: 12, bottom: 12 })
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f5f5f5')

      if (this.showPayDialog) {
        this.PaymentDialog()
      }
    }
    .width('100%')
    .height('100%')
  }
}
