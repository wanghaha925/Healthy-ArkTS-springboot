import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { UserDevice, userDeviceDao } from '../database/UserDeviceDao'

@Entry
@Component
struct MyDevices {
  @State items: UserDevice[] = []
  @State isLoading: boolean = true

  aboutToAppear(): void {
    this.loadList()
  }

  onPageShow(): void {
    this.loadList()
  }

  async loadList(): Promise<void> {
    this.isLoading = true
    try {
      const userId = AppStorage.get<number>('userId') ?? 1
      this.items = await userDeviceDao.findByUserId(userId)
    } catch (error) {
      console.error('load my devices failed', JSON.stringify(error))
      promptAction.showToast({ message: '加载失败，请检查后端服务' })
    } finally {
      this.isLoading = false
    }
  }

  async confirmDelete(id: number | undefined, name: string | undefined): Promise<void> {
    if (id === undefined || id <= 0) {
      return
    }
    try {
      const result = await promptAction.showDialog({
        title: '移除确认',
        message: `确定要从我的设备中移除「${name ?? '该设备'}」吗？`,
        buttons: [
          { text: '取消', color: '#666666' },
          { text: '移除', color: '#e53935' }
        ]
      })
      if (result.index !== 1) {
        return
      }
      await userDeviceDao.delete(id)
      promptAction.showToast({ message: '已移除' })
      await this.loadList()
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('delete device failed', msg)
      promptAction.showToast({ message: `移除失败: ${msg}`, duration: 5000 })
    }
  }

  formatTime(raw: string | undefined): string {
    if (!raw) {
      return '--'
    }
    if (raw.length >= 10) {
      return raw.slice(0, 10)
    }
    return raw
  }

  @Builder
  deviceRow(item: UserDevice) {
    Row({ space: 12 }) {
      Image($rawfile(item.device_image ?? ''))
        .width(70)
        .height(70)
        .borderRadius(8)
        .backgroundColor('#f0f0f0')
        .objectFit(ImageFit.Cover)
        .alt($r('app.media.startIcon'))

      Column({ space: 6 }) {
        Text(item.device_name ?? '--')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#222')
        Text(`${item.device_brand ?? '--'} · ${item.device_price ?? ''}`)
          .fontSize(12)
          .fontColor('#888')
        Text(`添加于 ${this.formatTime(item.purchase_time)}`)
          .fontSize(11)
          .fontColor('#aaa')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Button('移除')
        .height(32)
        .fontSize(12)
        .backgroundColor('#e53935')
        .fontColor(Color.White)
        .onClick(() => this.confirmDelete(item.id, item.device_name))
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(10)
  }

  build() {
    Column() {
      NavBar({ title: '我的设备' })

      if (this.isLoading) {
        Column() {
          Text('加载中...').fontSize(14).fontColor('#999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.items.length === 0) {
        Column({ space: 16 }) {
          Text('还没有添加任何设备').fontSize(15).fontColor('#999')
          Button('去商城逛逛')
            .height(40)
            .fontSize(14)
            .backgroundColor('#3f51b5')
            .fontColor(Color.White)
            .onClick(() => router.back())
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 10 }) {
          ForEach(this.items, (item: UserDevice) => {
            ListItem() {
              this.deviceRow(item)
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
  }
}
