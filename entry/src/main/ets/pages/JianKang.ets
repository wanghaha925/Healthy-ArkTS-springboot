import { router } from "@kit.ArkUI"
import { healthyDao } from "../database/HealthyBeanDao";
import { Sport, sportDao } from "../database/SportBeanDao";
import { VitalSign, vitalSignDao } from "../database/VitalSignDao";
import Echarts from "./Echarts";
import { EChartsOption } from "./ViewModel";

@Component
export default struct JianKang{
  private readonly refreshIntervalMs: number = 15000

  @State heartRate: string = '--'
  @State maxRate: string = '--'
  @State stateRate: string = '--'
  @State lacticAcidValveHeartRate: string = '--'
  @State sleepTime: string = '--'
  @State bloodPressure: string = '--/--'
  @State isLoadingChart1: boolean = true
  @State isLoadingChart2: boolean = true
  refreshTimer: number = -1

  aboutToAppear(): void {
    this.loadRemoteData()
    this.refreshTimer = setInterval(() => {
      this.loadRemoteData()
    }, this.refreshIntervalMs)
  }

  aboutToDisappear(): void {
    if (this.refreshTimer > 0) {
      clearInterval(this.refreshTimer)
      this.refreshTimer = -1
    }
  }

  async loadRemoteData(): Promise<void> {
    try {
      const userId = AppStorage.get<number>('userId') ?? 1
      const healthy = await healthyDao.findByUserId(userId)
      const sports = await sportDao.findAll()
      const userSports = sports.filter((item: Sport) => item.user_id === userId)

      if (healthy) {
        this.heartRate = healthy.heart_rate ?? '--'
        this.maxRate = healthy.max_rate ?? '--'
        this.stateRate = healthy.state_rate ?? '--'
        this.lacticAcidValveHeartRate = healthy.lactic_acid_valve_heart_rate ?? '--'
        this.sleepTime = healthy.sleep_time ?? '--'
        this.bloodPressure = healthy.blood_pressure ?? '--/--'
      }

      if (userSports.length > 0) {
        const ordered = userSports.reverse()
        this.option.xAxis[0].data = ordered.map((item: Sport) => item.create_time)
        this.option.series[0].data = ordered.map((item: Sport) => Number(item.calorie || 0))
        this.option.series[1].data = ordered.map((item: Sport) => Number(item.average_heartbeat || 0))
        this.myEchart?.render(this.option)
        this.isLoadingChart1 = false
      }

      const vitalSigns = await vitalSignDao.findRecentByUserId(userId, 10)
      if (vitalSigns.length > 0) {
        const orderedVitalSigns: VitalSign[] = vitalSigns.reverse()
        this.option2.xAxis[0].data = orderedVitalSigns.map((item: VitalSign) =>
          `${item.sample_time}`.split(' ').slice(-1)[0]
        )
        this.option2.series[0].data = orderedVitalSigns.map((item: VitalSign) =>
          Number(item.systolic ?? 0)
        )
        this.option2.series[1].data = orderedVitalSigns.map((item: VitalSign) =>
          Number(item.respiratory_rate ?? 0)
        )
        this.myEchart2?.render(this.option2)
        this.isLoadingChart2 = false
      } else if (healthy && healthy.blood_pressure) {
        const bloodPressure = Number((healthy.blood_pressure ?? '0/0').split('/')[0])
        this.option2.xAxis[0].data = [new Date().toLocaleTimeString()]
        this.option2.series[0].data = [bloodPressure]
        this.option2.series[1].data = [0]
        this.myEchart2?.render(this.option2)
        this.isLoadingChart2 = false
      }
    } catch (error) {
      console.error('Load remote health data failed', JSON.stringify(error))
      this.isLoadingChart1 = false
      this.isLoadingChart2 = false
    }
  }

  //图表实例
  myEchart: Echarts | null = null

  myEchart2: Echarts | null = null
  /*
   * 图表配置
   */
  option: EChartsOption = {
    //标题
    title: {
      text: '运动数据'
    },
    //x轴配置
    xAxis: [
      {
        type: 'category',
        data: []
      }
    ],
    //y轴配置
    yAxis: [
      {
        type: 'value'
      }
    ],
    legend: {},
    //数据配置
    series: [
      {
        data: [],
        type: 'line',
        name: '运动消耗卡路里',
        markLine: {
          data: [{ type: 'average', name: 'Avg' }]
        }
      },
      {
        data: [],
        type: 'line',
        name: '平均心跳',
        markLine: {
          data: [{ type: 'average', name: 'Avg' }]
        }
      }
    ]
  };

  option2 : EChartsOption = {
  title: {
    text: '实时血压和呼吸频率'
  },
  tooltip: {
    trigger: 'axis',
    axisPointer: {
      type: 'cross',
      label: {
        backgroundColor: '#283b56'
      }
    }
  },
  legend: {
    top:"5%"
  },
  toolbox: {
    show: false
  },
  dataZoom: {
    show: false,
    start: 0,
    end: 100
  },
  xAxis: [
    {
      type: 'category',
      boundaryGap: true,
      data: []
    }
  ],
  yAxis: [
    {
      type: 'value',
      scale: true,
      name: 'mmHg',
      max: 200,
      min: 60,
      boundaryGap: [0.2, 0.2]
    },
    {
      type: 'value',
      scale: true,
      name: '次/分',
      max: 30,
      min: 0,
      boundaryGap: [0.2, 0.2]
    }
  ],
  series: [
    {
      name: '血压',
      type: 'bar',
      yAxisIndex: 0,
      data: []
    },
    {
      name: '呼吸频率',
      type: 'line',
      yAxisIndex: 1,
      data: []
    }
  ]
};




  build() {
    Scroll(){
      Column({space:10}) {
        Text("健康")
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .width("100%")
          .margin({
            left:20,
            top:20
          })

        Column(){
          Column({space:10}){
            Row({space:10}){
              Image($r("app.media.xl"))
                .width(30)
                .aspectRatio(1)
              Text("心率")
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.Red)
            }
            .width("100%")
            Column({space:6}){
              Text("实时心率")
                .fontSize(14)
                .fontColor(Color.Gray)
                .width("100%")

              Text(){
                Span(this.heartRate)
                  .fontWeight(FontWeight.Bold)
                Span(" 次/分")
              }
              .fontSize(16)

              .width("100%")
            }
            .width("100%")


            Row(){
              Column({space:6}){
                Text("最大心率")
                  .fontSize(14)
                  .fontColor(Color.Gray)

                Text(){
                  Span(this.maxRate)
                    .fontWeight(FontWeight.Bold)
                  Span(" 次/分")
                }
                .fontSize(16)

              }
              Column({space:6}){
                Text("静息心率")
                  .fontSize(14)
                  .fontColor(Color.Gray)

                Text(){
                  Span(this.stateRate)
                    .fontWeight(FontWeight.Bold)
                  Span(" 次/分")
                }
                .fontSize(16)

              }
              Column({space:6}){
                Text("乳酸阀心率")
                  .fontSize(14)
                  .fontColor(Color.Gray)

                Text(){
                  Span(this.lacticAcidValveHeartRate)
                    .fontWeight(FontWeight.Bold)
                  Span(" 次/分")
                }
                .fontSize(16)

              }
            }
            .width("100%")
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding(20)
          .width("100%")
          .backgroundColor(Color.White)
          .borderRadius(10)
          .shadow({
            color:"#efefef",
            radius:10,
            offsetX:0,
            offsetY:0
          })
        }
        .padding(10)
        .width("100%")

        Column(){
          Column({space:10}){
            Row({space:10}){
              Image($r("app.media.sm"))
                .width(30)
                .aspectRatio(1)
              Text("睡眠")
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor("#A214DF")
            }
            .width("100%")

            Text(){
              Span(this.sleepTime)
                .fontWeight(FontWeight.Bold)
                .fontSize(16)
            }
            .width("100%")
          }
          .padding(20)
          .width("100%")
          .backgroundColor(Color.White)
          .borderRadius(10)
          .shadow({
            color:"#efefef",
            radius:10,
            offsetX:0,
            offsetY:0
          })
        }
        .padding(10)
        .width("100%")

        Column(){
          Column({space:10}){
            Row({space:10}){
              Image($r("app.media.xy"))
                .width(30)
                .aspectRatio(1)
              Text("血压")
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor("#A214DF")
            }
            .width("100%")

            Text(){
              Span(this.bloodPressure)
                .fontWeight(FontWeight.Bold)
                .fontSize(16)
              Span("高压/低压")
                .fontSize(14)
            }
            .width("100%")
          }
          .padding(20)
          .width("100%")
          .backgroundColor(Color.White)
          .borderRadius(10)
          .shadow({
            color:"#efefef",
            radius:10,
            offsetX:0,
            offsetY:0
          })
        }
        .padding(10)
        .width("100%")

        Column(){
          Row({ space: 10 }) {
            Text('运动数据').fontSize(16).fontWeight(FontWeight.Bold).layoutWeight(1)
            Button('添加数据')
              .height(34)
              .fontSize(14)
              .backgroundColor('#3f51b5')
              .fontColor(Color.White)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SportInput' })
              })
            Button('删除数据')
              .height(34)
              .fontSize(14)
              .backgroundColor('#e53935')
              .fontColor(Color.White)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SportManage' })
              })
          }
          .width('100%')
          .padding({ left: 10, right: 10, bottom: 6 })

          Column(){
            if (this.isLoadingChart1) {
              Column() {
                Text('加载中...')
                  .fontSize(14)
                  .fontColor('#999')
                  .margin({ top: 130 })
              }
              .width('100%')
              .height(300)
              .justifyContent(FlexAlign.Center)
            } else {
              Echarts({
                eHeight: 300,
                //回调
                renderCallBack: (e: Echarts) => {
                  this.myEchart = e
                  //初次渲染组件，接口获取数据是异步此时this.option可能还没有新数据
                  this.myEchart.render(this.option)
                }
              })
            }
          }
        }
        .padding(10)
        .width("100%")

        Column(){
          Row({ space: 10 }) {
            Text('血压 / 呼吸').fontSize(16).fontWeight(FontWeight.Bold).layoutWeight(1)
            Button('添加数据')
              .height(34)
              .fontSize(14)
              .backgroundColor('#3f51b5')
              .fontColor(Color.White)
              .onClick(() => {
                router.pushUrl({ url: 'pages/VitalSignInput' })
              })
            Button('删除数据')
              .height(34)
              .fontSize(14)
              .backgroundColor('#e53935')
              .fontColor(Color.White)
              .onClick(() => {
                router.pushUrl({ url: 'pages/VitalSignManage' })
              })
          }
          .width('100%')
          .padding({ left: 10, right: 10, bottom: 6 })

          Column(){
            if (this.isLoadingChart2) {
              Column() {
                Text('加载中...')
                  .fontSize(14)
                  .fontColor('#999')
                  .margin({ top: 180 })
              }
              .width('100%')
              .height(400)
              .justifyContent(FlexAlign.Center)
            } else {
              Echarts({
                eHeight: 400,
                //回调
                renderCallBack: (e: Echarts) => {
                  this.myEchart2 = e
                  //初次渲染组件，接口获取数据是异步此时this.option可能还没有新数据
                  this.myEchart2.render(this.option2)
                }
              })
            }
          }
        }
        .padding(10)
        .width("100%")

      }
    }
    .align(Alignment.Top)
    .width("100%")
    .height("100%")
  }
}
