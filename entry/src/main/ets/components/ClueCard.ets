/**
 * ClueCard.ets
 * 线索板上的单条线索卡片：收起态只显示标签与摘要，点击展开完整描述。
 */
import { ClueDef } from '../model/GameTypes';

@Component
export struct ClueCard {
  @Prop clue: ClueDef;
  @State expanded: boolean = false;

  build() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(this.clue.tag)
          .fontSize(11)
          .fontColor('#0E1116')
          .backgroundColor('#7C9CBF')
          .borderRadius(6)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        Text(this.clue.name)
          .fontSize(15)
          .fontColor('#E6E9EF')
          .fontWeight(FontWeight.Medium)
        Blank()
        Text(this.expanded ? '收起' : '查阅')
          .fontSize(12)
          .fontColor('#7C9CBF')
      }
      .width('100%')

      Text(this.clue.summary)
        .fontSize(13)
        .fontColor('#9AA3B2')
        .width('100%')

      if (this.expanded) {
        Divider().color('#2A303B')
        Text(this.clue.detail)
          .fontSize(13)
          .lineHeight(21)
          .fontColor('#C9D2DE')
          .width('100%')
          .transition(TransitionEffect.OPACITY.animation({ duration: 220 }))
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#171C25')
    .borderRadius(14)
    .onClick(() => {
      animateTo({ duration: 220, curve: Curve.EaseOut }, () => {
        this.expanded = !this.expanded;
      });
    })
  }
}
