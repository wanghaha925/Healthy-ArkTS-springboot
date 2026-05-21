import { HealthyNews, healthyNewsDao } from "../database/HealthyNewsBeanDao"
import { router } from "@kit.ArkUI"

@Component
export default struct Home{
  @State healthyList: HealthyNews[] = []
  @State filteredList: HealthyNews[] = []
  @State searchText: string = ''

  aboutToAppear(): void {
    healthyNewsDao.findAll().then((res) => {
      this.healthyList = res
      this.filteredList = res
    })
  }

  // 搜索过滤方法
  filterList(): void {
    if (this.searchText.trim() === '') {
      this.filteredList = this.healthyList
    } else {
      const keyword = this.searchText.toLowerCase()
      this.filteredList = this.healthyList.filter(item =>
        (item.title ?? '').toLowerCase().includes(keyword)
      )
    }
  }

  // 获取图片资源（支持本地和网络图片）
  getImageSource(source: string | undefined): string | Resource {
    if (!source) {
      return $r('app.media.startIcon') // 默认图片
    }
    // 如果是rawfile路径，转换为$rawfile
    if (source.startsWith('rawfile/')) {
      const path = source.replace('rawfile/', '')
      return $rawfile(path)
    }
    // 如果是http/https，直接返回URL
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return source
    }
    // 其他情况返回默认图片
    return $r('app.media.startIcon')
  }

  build() {
    Scroll(){
      Column({space:10}) {
        Swiper(){
          Image($r("app.media.i"))
            .width("100%")
            .height(150)
            .objectFit(ImageFit.Cover)
          Image($r("app.media.i2"))
            .width("100%")
            .height(150)
            .objectFit(ImageFit.Cover)
          Image($r("app.media.i3"))
            .width("100%")
            .height(150)
            .objectFit(ImageFit.Cover)
        }
        .width("100%")
        .height(150)

        // 标题 + 搜索框
        Row() {
          Text("热门项目")
            .fontSize(18)
            .fontWeight(FontWeight.Medium)

          // 搜索框
          TextInput({ placeholder: '搜索...', text: this.searchText })
            .width(180)
            .height(36)
            .fontSize(14)
            .backgroundColor('#F5F5F5')
            .borderRadius(18)
            .padding({ left: 12, right: 12 })
            .margin({ left: 12 })
            .onChange((value: string) => {
              this.searchText = value
              this.filterList()
            })
        }
        .width("100%")
        .padding({ left: 10, right: 10 })
        .justifyContent(FlexAlign.SpaceBetween)

        Column({
          space:10
        }){

          List(){
            ForEach(this.filteredList, (item: HealthyNews) => {
                ListItem(){
                  Row(){
                    Image(this.getImageSource(item.image_source))
                      .height(90)
                      .aspectRatio(1)
                      .objectFit(ImageFit.Cover)
                    Column({space:6}){
                      Text(item.title)
                        .fontSize(18)
                        .maxLines(1)
                      Text(item.content)
                        .fontSize(14)
                        .width("100%")
                        .maxLines(3)

                      Row({space:6}){
                        Text(item.create_time)
                          .fontSize(10)
                          .fontColor(Color.Gray)
                        Text(item.reporter)
                          .fontSize(10)
                          .fontColor(Color.Gray)
                      }
                      .width("100%")
                    }
                    .padding(10)
                    .layoutWeight(1)
                  }
                  .backgroundColor(Color.White)
                  .borderRadius(10)
                  .padding(10)
                  .shadow({
                    color:"#efefef",
                    radius:10,
                    offsetX:0,
                    offsetY:0
                  })
                }
                .onClick(()=>{
                  AppStorage.setOrCreate("item",item)
                  router.pushUrl({
                    url:"pages/ActivityDetail"
                  })
                })
            })
          }

          // 无搜索结果提示
          if (this.searchText && this.filteredList.length === 0) {
            Text('未找到相关内容')
              .fontSize(14)
              .fontColor('#999')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding(40)
          }

        }
        .padding(10)


      }
    }
  }
}