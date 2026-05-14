/**
 * echart配置数据类型定义
 */
export interface EChartsOption {
  grid?: EchartGrid,
  title?: EChartsTitle;
  tooltip?: EChartsTooltip;
  legend?: EChartsLegend;
  xAxis: EChartsXAxis[];
  yAxis: EChartsYAxis[];
  series: EChartsSeries[];
  toolbox?:EChartsToolBox,
  dataZoom?:EChartsDataZoom
}

export interface EChartsDataZoom{
  show:boolean
  start:number
  end:number
}

export interface EChartsToolBox{
  show:boolean
  feature?:EChartsToolBoxFeature
}

export interface EChartsToolBoxFeature{
  dataView:EChartsToolBoxFeatureDataView
  restore:EChartsToolBoxFeatureRestore
  saveAsImage:EChartsToolBoxFeatureSaveAsImage
}

export interface EChartsToolBoxFeatureDataView{
  readOnly:boolean
}

export interface EChartsToolBoxFeatureRestore{
}


export interface EChartsToolBoxFeatureSaveAsImage{
}


export  interface EchartGrid {
  top?: number|string
  bottom?: number|string
  left?: number|string
  right?: number|string
}

export interface EChartsTitle {
  text?: string;
}

export interface EChartsTooltip {
  trigger:string,
  axisPointer:EChartsAxisPointer
}

export interface EChartsAxisPointer{
  type:string
  label:EChartsAxisPointerLabel
}
export interface EChartsAxisPointerLabel{
  backgroundColor:string
}


export interface EChartsLegend {
  show?:boolean
  data?: string[];
  top?:string
}


export interface EChartsXAxis {
  type?: string;
  data: string[]|number[];
  axisLine?: XAxisAxisLine;
  axisTick?: XAxisAxisTick
  boundaryGap?: boolean | Array<string>
  axisLabel?: AxisLabel

}

export interface XAxisAxisLine {
  show?: boolean
}

export interface XAxisAxisTick {
  show?: boolean
}


export interface EChartsYAxis {
  type?: string
  splitLine?: YAxisSplitLine
  splitNumber?: number
  min?: number
  max?: number
  scale?: boolean
  interval?: number
  name?:string
  boundaryGap?: boolean | Array<number>
}

export interface AxisLabel {
  show?: boolean
  formatter?: string | ((value: number | string, index: number) => string)
}

export interface YAxisSplitLine {
  lineStyle?: AxisSplitLineLineStyle
}

export interface AxisSplitLineLineStyle {
  type?: string
}

export interface MarkLineStyle{
  data:MarkLineDataStyle[]
}

export interface MarkLineDataStyle{
  type:string
  name:string
}

export interface EChartsSeries {
  name?: string;
  type?: string;
  data: number[]|string[];
  markLine?: MarkLineStyle
  xAxisIndex?:number
  yAxisIndex?:number
}
