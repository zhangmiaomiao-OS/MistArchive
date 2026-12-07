/**
 * StatusBar.ets
 * 关键状态提示条：阶段进度、线索计数、当前场景。
 * 抽成组件是为了让探索页、线索板、推理页三处的状态口径完全一致。
 */
import { RuleEngine } from '../service/RuleEngine';
import { CLUE_TOTAL } from '../data/StoryData';

@Component
export struct StatusBar {
  @Prop stage: number = 1;
  @Prop clueCount: number = 0;
  @Prop sceneName: string = '';

  @Builder
  stepDot(index: number, label: string) {
    Column({ space: 6 }) {
      Circle()
        .width(18)
        .height(18)
        .fill(this.stage >= index ? '#7C9CBF' : '#2A303B')
      Text(label)
        .fontSize(11)
        .fontColor(this.stage >= index ? '#C9D5E3' : '#5A6270')
    }
    .layoutWeight(1)
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Text(RuleEngine.stageLabel(this.stage))
          .fontSize(14)
          .fontColor('#E6E9EF')
          .fontWeight(FontWeight.Medium)
        Blank()
        Text('线索 ' + this.clueCount + ' / ' + CLUE_TOTAL)
          .fontSize(14)
          .fontColor('#9FB2C9')
      }
      .width('100%')

      Row() {
        this.stepDot(1, '接受调查')
        this.stepDot(2, '搜集线索')
        this.stepDot(3, '验证推理')
        this.stepDot(4, '作出判断')
      }
      .width('100%')

      if (this.sceneName.length > 0) {
        Text('当前位置：' + this.sceneName)
          .fontSize(12)
          .fontColor('#7A8494')
          .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#141922')
    .borderRadius(16)
  }
}
