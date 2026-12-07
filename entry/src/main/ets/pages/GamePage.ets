/**
 * GamePage.ets
 * 探索页：场景切换 + 事件节点列表 + 节点详情与选择。
 * 三条约束在这一页体现得最直接：节点要被线索解锁、选择会留下标记、每次操作都自动存档。
 */
import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { ChoiceDef, EventNode, SceneDef, ClueDef } from '../model/GameTypes';
import { GameState } from '../model/GameState';
import { GameStore } from '../viewmodel/GameStore';
import { RuleEngine } from '../service/RuleEngine';
import { SCENES, nodesOfScene, findScene, findNode, findClue } from '../data/StoryData';
import { StatusBar } from '../components/StatusBar';

@Entry
@Component
struct GamePage {
  @State state: GameState = GameStore.get().state;
  @State activeSceneId: string = 'S1';
  @State activeNodeId: string = '';
  @State activeTitle: string = '';
  @State activePlace: string = '';
  @State activeNarrative: string = '';
  @State activeChoices: ChoiceDef[] = [];
  @State latestClue: string = '';
  @State panelOffset: number = 20;

  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    const currentNode: EventNode | undefined = findNode(this.state.currentNodeId);
    const savedScene: SceneDef | undefined = currentNode === undefined ? undefined : findScene(currentNode.sceneId);
    if (savedScene !== undefined) {
      this.activeSceneId = savedScene.id;
    }
    animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
      this.panelOffset = 0;
    });
  }

  currentSceneTitle(): string {
    const scene: SceneDef | undefined = findScene(this.activeSceneId);
    return scene === undefined ? '' : scene.name + ' · ' + scene.subtitle;
  }

  nodeLocked(nodeId: string): boolean {
    return !RuleEngine.canEnter(nodeId, this.state);
  }

  async openNode(nodeId: string): Promise<void> {
    const node: EventNode | undefined = findNode(nodeId);
    if (node === undefined) {
      return;
    }
    const before: number = this.state.clueIds.length;
    const state: GameState = await GameStore.get().enterNode(this.context, nodeId);
    const moved: boolean = state.currentNodeId === nodeId;
    if (!moved) {
      promptAction.showToast({ message: GameStore.get().lastMessage });
      this.state = state;
      return;
    }
    this.state = state;
    this.activeNodeId = nodeId;
    this.activeTitle = node.title;
    this.activePlace = node.place;
    const blocked: boolean = node.awardClue.length > 0 && state.clueIds.length === before;
    this.activeNarrative = blocked && node.blockedNarrative.length > 0 ? node.blockedNarrative : node.narrative;
    this.activeChoices = node.choices;
    const gained: ClueDef | undefined = state.clueIds.length > before
      ? findClue(state.clueIds[state.clueIds.length - 1]) : undefined;
    this.latestClue = gained === undefined ? '' : gained.name;
    if (gained !== undefined) {
      promptAction.showToast({ message: '获得线索：' + gained.name });
    }
  }

  async pickChoice(choice: ChoiceDef): Promise<void> {
    const node: EventNode | undefined = findNode(this.activeNodeId);
    if (node === undefined) {
      return;
    }
    const state: GameState = await GameStore.get().choose(this.context, this.activeNodeId, choice.id);
    this.state = state;
    promptAction.showToast({ message: GameStore.get().lastMessage });
    if (node.isJudgment) {
      router.pushUrl({ url: 'pages/DeductionPage' });
      return;
    }
    if (choice.nextNodeId.length > 0) {
      await this.openNode(choice.nextNodeId);
    }
  }

  @Builder
  sceneTab(scene: SceneDef) {
    Column({ space: 6 }) {
      Text(scene.name)
        .fontSize(13)
        .fontColor(this.activeSceneId === scene.id ? '#0E1116' : '#AEB7C6')
      Text(scene.subtitle)
        .fontSize(10)
        .fontColor(this.activeSceneId === scene.id ? '#38424F' : '#66707F')
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .backgroundColor(this.activeSceneId === scene.id ? '#7C9CBF' : '#171C25')
    .borderRadius(12)
    .onClick(() => {
      this.activeSceneId = scene.id;
      this.activeNodeId = '';
    })
  }

  @Builder
  nodeRow(node: EventNode) {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(node.title)
          .fontSize(15)
          .fontColor(this.nodeLocked(node.id) ? '#616A78' : '#E6E9EF')
          .fontWeight(FontWeight.Medium)
        if (this.state.enteredNodeIds.indexOf(node.id) >= 0) {
          Text('已查')
            .fontSize(10)
            .fontColor('#7C9CBF')
            .border({ width: 1, color: '#3C4A5C' })
            .borderRadius(4)
            .padding({ left: 4, right: 4 })
        }
        Blank()
        Text(this.nodeLocked(node.id) ? '未解锁' : '进入')
          .fontSize(12)
          .fontColor(this.nodeLocked(node.id) ? '#616A78' : '#7C9CBF')
      }
      .width('100%')

      Text(node.place)
        .fontSize(12)
        .fontColor('#7A8494')
        .width('100%')

      if (this.nodeLocked(node.id)) {
        Text(RuleEngine.enterBlockedHint(node.id, this.state))
          .fontSize(11)
          .fontColor('#8A6E4A')
          .width('100%')
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#141922')
    .borderRadius(12)
    .opacity(this.nodeLocked(node.id) ? 0.72 : 1)
    .onClick(() => {
      if (this.nodeLocked(node.id)) {
        promptAction.showToast({ message: RuleEngine.enterBlockedHint(node.id, this.state) });
        return;
      }
      this.openNode(node.id);
    })
  }

  @Builder
  detailPanel() {
    Column({ space: 14 }) {
      Row() {
        Text(this.activePlace)
          .fontSize(12)
          .fontColor('#7C9CBF')
        Blank()
        Text('返回场景')
          .fontSize(12)
          .fontColor('#8B95A5')
          .onClick(() => {
            this.activeNodeId = '';
          })
      }
      .width('100%')

      Text(this.activeTitle)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F2F5FA')
        .width('100%')

      Text(this.activeNarrative)
        .fontSize(14)
        .lineHeight(25)
        .fontColor('#C3CBD8')
        .width('100%')

      if (this.latestClue.length > 0) {
        Row({ space: 6 }) {
          Text('新线索')
            .fontSize(11)
            .fontColor('#0E1116')
            .backgroundColor('#7C9CBF')
            .borderRadius(4)
            .padding({ left: 5, right: 5, top: 1, bottom: 1 })
          Text(this.latestClue)
            .fontSize(12)
            .fontColor('#9FB2C9')
        }
      }

      Divider().color('#232A35')

      ForEach(this.activeChoices, (item: ChoiceDef) => {
        Column({ space: 4 }) {
          Button(item.label)
            .width('100%')
            .height(46)
            .fontSize(14)
            .borderRadius(12)
            .backgroundColor(RuleEngine.isChoiceAvailable(item, this.state) ? '#1E2633' : '#161B23')
            .fontColor(RuleEngine.isChoiceAvailable(item, this.state) ? '#DCE3EC' : '#5F6875')
            .onClick(() => {
              if (!RuleEngine.isChoiceAvailable(item, this.state)) {
                promptAction.showToast({ message: item.blockedHint });
                return;
              }
              this.pickChoice(item);
            })
          Text(item.hint)
            .fontSize(11)
            .fontColor('#6F7887')
            .width('100%')
        }
        .width('100%')
      }, (item: ChoiceDef) => item.id)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#10151D')
    .borderRadius(16)
    .translate({ y: this.panelOffset })
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Text('迷雾档案')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#E6E9EF')
        Blank()
        Text('线索板')
          .fontSize(13)
          .fontColor('#7C9CBF')
          .onClick(() => {
            router.pushUrl({ url: 'pages/ClueBoardPage' });
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12 })

      StatusBar({
        stage: RuleEngine.stageOf(this.state),
        clueCount: this.state.clueIds.length,
        sceneName: this.currentSceneTitle()
      })
        .margin({ left: 16, right: 16 })

      Row({ space: 8 }) {
        ForEach(SCENES, (scene: SceneDef) => {
          this.sceneTab(scene)
        }, (scene: SceneDef) => scene.id)
      }
      .padding({ left: 16, right: 16 })

      Scroll() {
        Column({ space: 10 }) {
          if (this.activeNodeId.length === 0) {
            ForEach(nodesOfScene(this.activeSceneId), (node: EventNode) => {
              this.nodeRow(node)
            }, (node: EventNode) => node.id)
          } else {
            this.detailPanel()
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 24 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0E1116')
    .padding({ top: 8 })
  }
}
