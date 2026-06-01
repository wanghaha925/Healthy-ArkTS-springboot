import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { UserDevice, userDeviceDao } from '../database/UserDeviceDao'
import ApiConfig from '../common/utils/ApiConfig'

class StoreItem {
  name: string
  brand: string
  price: string
  image: string
  desc: string

  constructor(name: string, brand: string, price: string, image: string, desc: string) {
    this.name = name
    this.brand = brand
    this.price = price
    this.image = image
    this.desc = desc
  }
}

const STORE_ITEMS: StoreItem[] = [
  new StoreItem('智能手环 Pro', '小米', '¥299', 'device/band.png', '心率、睡眠、血氧实时监测'),
  new StoreItem('电子血压计', '鱼跃', '¥459', 'device/bp.png', '上臂式自动测压，医用级精度'),
  new StoreItem('电子体温计', '欧姆龙', '¥129', 'device/thermo.png', '腋下/口腔双用，1 秒读数'),
  new StoreItem('智能体重秤', '华为', '¥199', 'device/scale.png', '体脂率、BMI、肌肉量分析'),
  new StoreItem('指夹式血氧仪', '迈瑞', '¥229', 'device/spo2.png', '血氧饱和度 + 脉率监测'),
  new StoreItem('颈椎按摩仪', 'SKG', '¥499', 'device/massager.png', '低频脉冲缓解肩颈酸痛')
]

const POLL_INTERVAL_MS: number = 2000
const POLL_MAX_ATTEMPTS: number = 150

@Entry
@Component
struct DeviceStore {
  @State addedNames: string[] = []
  @State isLoading: boolean = true
  @State showPayDialog: boolean = false
  @State currentItem: StoreItem | null = null
  @State selectedPayMethod: string = 'wechat'
  @State isPaying: boolean = false
  @State payStage: string = 'method'
  @State qrUrl: string = ''
  private successTimer: number = -1
  private pollTimer: number = -1
  private pollAttempts: number = 0
  private orderIdInProgress: number = 0

  aboutToAppear(): void {
    this.loadAdded()
  }

  onPageShow(): void {
    this.loadAdded()
  }

  aboutToDisappear(): void {
    this.clearSuccessTimer()
    this.clearPollTimer()
  }

  async loadAdded(): Promise<void> {
    try {
      const userId = AppStorage.get<number>('userId') ?? 1
      const list = await userDeviceDao.findByUserId(userId)
      this.addedNames = list
        .filter((d: UserDevice) => d.pay_status === 1)
        .map((d: UserDevice) => d.device_name ?? '')
        .filter((name: string) => name.length > 0)
    } catch (error) {
      console.error('load user devices failed', JSON.stringify(error))
    } finally {
      this.isLoading = false
    }
  }

  isAdded(name: string): boolean {
    return this.addedNames.indexOf(name) >= 0
  }

  openPayDialog(item: StoreItem): void {
    if (this.isAdded(item.name)) {
      return
    }
    this.currentItem = item
    this.selectedPayMethod = 'wechat'
    this.payStage = 'method'
    this.showPayDialog = true
  }

  async startScanPayment(): Promise<void> {
    const item = this.currentItem
    if (!item) {
      return
    }
    this.isPaying = true
    try {
      const userId = AppStorage.get<number>('userId') ?? 1
      const payload = new UserDevice(0, userId, item.name, item.brand,
        item.price, item.image, '', '', 0, '')
      this.orderIdInProgress = await userDeviceDao.insert(payload)
      this.qrUrl = `${ApiConfig.BASE_URL}/user-devices/${this.orderIdInProgress}/qrcode?t=${Date.now()}`
      this.payStage = 'qrcode'
      this.startPolling()
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('create order failed', msg)
      promptAction.showToast({ message: `创建订单失败: ${msg}`, duration: 5000 })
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
    this.pollAttempts += 1
    if (this.pollAttempts > POLL_MAX_ATTEMPTS) {
      this.clearPollTimer()
      promptAction.showToast({ message: '订单超时未支付，请重新发起', duration: 4000 })
      this.resetDialog()
      return
    }
    if (this.orderIdInProgress <= 0) {
      return
    }
    try {
      const order: UserDevice = await userDeviceDao.findById(this.orderIdInProgress)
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
    try {
      this.selectedPayMethod = payMethod
      const item = this.currentItem
      if (item) {
        this.addedNames = this.addedNames.concat([item.name])
      }
      this.payStage = 'success'
      this.successTimer = setTimeout(() => {
        this.resetDialog()
      }, 1800)
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('finish pay failed', msg)
      promptAction.showToast({ message: `支付失败: ${msg}`, duration: 5000 })
      this.resetDialog()
    }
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
    this.orderIdInProgress = 0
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
    return '确认购买'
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

  @Builder
  storeRow(item: StoreItem) {
    Row({ space: 12 }) {
      Image($rawfile(item.image))
        .width(80)
        .height(80)
        .borderRadius(8)
        .backgroundColor('#f0f0f0')
        .objectFit(ImageFit.Cover)
        .alt($r('app.media.startIcon'))

      Column({ space: 6 }) {
        Text(item.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#222')
        Text(`${item.brand} · ${item.desc}`)
          .fontSize(12)
          .fontColor('#888')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.price)
          .fontSize(16)
          .fontColor('#e53935')
          .fontWeight(FontWeight.Bold)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Button(this.isAdded(item.name) ? '已添加 ✓' : '立即购买')
        .height(34)
        .fontSize(12)
        .backgroundColor(this.isAdded(item.name) ? '#cccccc' : '#3f51b5')
        .fontColor(Color.White)
        .enabled(!this.isAdded(item.name))
        .onClick(() => this.openPayDialog(item))
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(10)
  }

  @Builder
  PayMethodRow(value: string, label: string, icon: string) {
    Row({ space: 10 }) {
      Text(icon).fontSize(20)
      Text(label).fontSize(15).fontColor('#333').layoutWeight(1)
      Radio({ value: value, group: 'pay' })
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
      Image($rawfile(this.currentItem?.image ?? ''))
        .width(60)
        .height(60)
        .borderRadius(8)
        .backgroundColor('#f0f0f0')
        .objectFit(ImageFit.Cover)
        .alt($r('app.media.startIcon'))

      Column({ space: 4 }) {
        Text(this.currentItem?.name ?? '')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#222')
        Text(this.currentItem?.brand ?? '')
          .fontSize(12)
          .fontColor('#888')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(this.currentItem?.price ?? '')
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

      Button(this.isPaying ? '创建订单中...' : '下一步：生成支付码')
        .layoutWeight(1)
        .height(44)
        .fontSize(15)
        .backgroundColor('#3f51b5')
        .fontColor(Color.White)
        .enabled(!this.isPaying)
        .onClick(() => this.startScanPayment())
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

    Text(this.currentItem?.price ?? '')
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

      Text(this.currentItem?.price ?? '')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333')

      Text('订单已加入「我的设备」')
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

  build() {
    Stack() {
      Column() {
        NavBar({ title: '健康商城' })

        Row() {
          Text('精选健康设备')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .layoutWeight(1)
          Button('我的设备 →')
            .height(32)
            .fontSize(13)
            .backgroundColor('#ffffff')
            .fontColor('#3f51b5')
            .borderRadius(16)
            .onClick(() => router.pushUrl({ url: 'pages/MyDevices' }))
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 8 })

        List({ space: 10 }) {
          ForEach(STORE_ITEMS, (item: StoreItem) => {
            ListItem() {
              this.storeRow(item)
            }
          }, (item: StoreItem) => item.name)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 12, right: 12, bottom: 12 })
        .scrollBar(BarState.Off)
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
