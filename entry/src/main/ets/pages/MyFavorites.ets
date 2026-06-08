// MyFavorites.ets —— 我的收藏（按登录用户隔离，数据来自 diet_favorite 关联 diet_advice）
import { router } from '@kit.ArkUI';
import { DietAdvice } from '../database/DietAdviceDao';
import { dietFavoriteDao } from '../database/DietFavoriteDao';

@Entry
@Component
struct MyFavorites {
  @State favorites: DietAdvice[] = [];
  @State loaded: boolean = false;

  // 每次显示都刷新（从详情页取消收藏返回后列表会同步更新）
  onPageShow(): void {
    this.loadFavorites();
  }

  private loadFavorites(): void {
    const userId = AppStorage.get<number>('userId') ?? 1;
    dietFavoriteDao.findFavorites(userId).then((res) => {
      this.favorites = res;
      this.loaded = true;
    }).catch((e: Object) => {
      console.error(`load favorites failed: ${e}`);
      this.loaded = true;
    });
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        Text("‹")
          .fontSize(30)
          .fontColor('#333333')
          .onClick(() => {
            router.back();
          })

        Text("我的收藏")
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ left: 12 })

        Blank()

        Text("❤").fontSize(18).fontColor('#E91E63')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .backgroundColor(Color.White)

      if (this.loaded && this.favorites.length === 0) {
        // 空态
        Column() {
          Text("🤍").fontSize(48).margin({ bottom: 12 })
          Text("还没有收藏任何饮食建议")
            .fontSize(15)
            .fontColor('#999999')
          Text("去饮食指南页点 ♡ 收藏吧")
            .fontSize(13)
            .fontColor('#BBBBBB')
            .margin({ top: 6 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.favorites, (item: DietAdvice) => {
            ListItem() {
              this.FavoriteCard(item)
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/DietDetailPage',
                params: { advice: item }
              });
            })
          }, (item: DietAdvice) => item.id.toString())

          ListItem().height(20)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 12 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  // 收藏卡片（样式与饮食指南页一致）
  @Builder FavoriteCard(item: DietAdvice) {
    Row() {
      Text(item.emoji)
        .fontSize(24)
        .width(48)
        .height(48)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.tintBackground(item.color))
        .borderRadius(24)
        .margin({ right: 14 })

      Column() {
        Row() {
          Text(item.title)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Blank()

          Text(item.tag)
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(item.color)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(12)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 8 })

        Text(item.content)
          .fontSize(15)
          .fontColor('#666666')
          .lineHeight(22)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .alignItems(VerticalAlign.Top)
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
  }

  // 把 tag 颜色淡化作为 emoji 圆头背景（与 YinShi 保持一致）
  private tintBackground(color: ResourceColor): string {
    const hex = (color as string) || '#607D8B';
    if (hex.startsWith('#') && hex.length === 7) {
      const r = parseInt(hex.substring(1, 3), 16);
      const g = parseInt(hex.substring(3, 5), 16);
      const b = parseInt(hex.substring(5, 7), 16);
      return `rgba(${r},${g},${b},0.12)`;
    }
    return '#F1F3F5';
  }
}
