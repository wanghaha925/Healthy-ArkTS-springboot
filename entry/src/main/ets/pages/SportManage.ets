import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { Sport, sportDao } from '../database/SportBeanDao'

@Entry
@Component
struct SportManage {
  @State items: Sport[] = []
  @State selectedIds: number[] = []
  @State isLoading: boolean = true
  @State allSelected: boolean = false

  aboutToAppear(): void {
    this.loadList()
  }

  async loadList(): Promise<void> {
    this.isLoading = true
    try {
      const userId = AppStorage.get<number>('userId') ?? 1
      const all = await sportDao.findAll()
      this.items = all.filter((item: Sport) => item.user_id === userId)
      this.selectedIds = []
      this.allSelected = false
    } catch (error) {
      console.error('load sport list failed', JSON.stringify(error))
      promptAction.showToast({ message: '加载失败，请检查后端服务' })
    } finally {
      this.isLoading = false
    }
  }

  isChecked(id: number | undefined): boolean {
    if (id === undefined) {
      return false
    }
    return this.selectedIds.indexOf(id) >= 0
  }

  toggleOne(id: number | undefined): void {
    if (id === undefined) {
      return
    }
    const idx = this.selectedIds.indexOf(id)
    if (idx >= 0) {
      const next = this.selectedIds.slice()
      next.splice(idx, 1)
      this.selectedIds = next
    } else {
      this.selectedIds = this.selectedIds.concat([id])
    }
    this.allSelected = this.selectedIds.length === this.items.length && this.items.length > 0
  }

  toggleAll(): void {
    if (this.allSelected) {
      this.selectedIds = []
      this.allSelected = false
    } else {
      this.selectedIds = this.items
        .map((item: Sport) => item.id ?? -1)
        .filter((id: number) => id > 0)
      this.allSelected = true
    }
  }

  async confirmDelete(): Promise<void> {
    if (this.selectedIds.length === 0) {
      promptAction.showToast({ message: '请先勾选要删除的数据' })
      return
    }
    try {
      const result = await promptAction.showDialog({
        title: '删除确认',
        message: `确定要删除选中的 ${this.selectedIds.length} 条运动数据吗？`,
        buttons: [
          { text: '取消', color: '#666666' },
          { text: '删除', color: '#e53935' }
        ]
      })
      if (result.index !== 1) {
        return
      }
      await Promise.all(this.selectedIds.map((id: number) => sportDao.delete(id)))
      promptAction.showToast({ message: '删除成功' })
      await this.loadList()
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('delete sport failed', msg)
      promptAction.showToast({ message: `删除失败: ${msg}`, duration: 5000 })
    }
  }

  build() {
    Column() {
      NavBar({ title: '管理运动数据' })

      Row({ space: 10 }) {
        Row({ space: 8 }) {
          Checkbox().select(this.allSelected).onChange(() => this.toggleAll())
          Text('全选').fontSize(16)
        }
        Blank()
        Text(`已选 ${this.selectedIds.length} / ${this.items.length}`)
          .fontSize(14)
          .fontColor('#666')
        Button('删除选中')
          .height(36)
          .fontSize(14)
          .backgroundColor('#e53935')
          .fontColor(Color.White)
          .onClick(() => this.confirmDelete())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.isLoading) {
        Column() {
          Text('加载中...').fontSize(14).fontColor('#999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.items.length === 0) {
        Column() {
          Text('暂无运动数据').fontSize(14).fontColor('#999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.items, (item: Sport) => {
            ListItem() {
              Row({ space: 10 }) {
                Checkbox()
                  .select(this.isChecked(item.id))
                  .onChange(() => this.toggleOne(item.id))
                Column({ space: 4 }) {
                  Text(`卡路里: ${item.calorie} 千卡`).fontSize(15).fontWeight(FontWeight.Bold)
                  Text(`平均心跳: ${item.average_heartbeat ?? '--'} 次/分`)
                    .fontSize(13)
                    .fontColor('#666')
                  Text(`时间: ${item.create_time}`).fontSize(12).fontColor('#999')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(8)
            }
          }, (item: Sport) => `${item.id}`)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 12, right: 12 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
