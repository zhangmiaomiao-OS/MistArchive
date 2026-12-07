/**
 * GameTypes.ets
 * 迷雾档案的数据契约层：所有剧情、线索、状态的类型定义集中在此，
 * 数据层（StoryData）、规则层（RuleEngine）、视图层（pages/components）都只依赖这里的接口。
 */

/** 场景：可探索地点，对应游戏中的三个调查区域 */
export interface SceneDef {
  id: string;
  name: string;
  subtitle: string;
  accent: string;
  order: number;
}

/** 线索：可查阅的证物，收集后进入线索板 */
export interface ClueDef {
  id: string;
  name: string;
  sceneId: string;
  tag: string;
  summary: string;
  detail: string;
}

/** 玩家的一个选择：可以奖励线索、写入标记、跳转节点 */
export interface ChoiceDef {
  id: string;
  label: string;
  hint: string;
  nextNodeId: string;
  addClue: string;
  setFlag: string;
  /** 需要已收集的线索，空串表示无门槛 */
  requiresClue: string;
  /** 需要已写入的剧情标记，空串表示无门槛 */
  requiresFlag: string;
  /** 门槛未满足时按钮下方显示的说明 */
  blockedHint: string;
}

/** 事件节点：一次可探索的调查动作，进入后产出叙事与选择 */
export interface EventNode {
  id: string;
  sceneId: string;
  title: string;
  place: string;
  narrative: string;
  requires: string[];
  awardClue: string;
  /** 若该标记已存在，则本节点不再奖励线索（选择改变了后续事件） */
  awardBlockedFlag: string;
  blockedNarrative: string;
  choices: ChoiceDef[];
  isJudgment: boolean;
}

/** 嫌疑人：最终指认的对象 */
export interface SuspectDef {
  id: string;
  name: string;
  role: string;
  desc: string;
}

/** 结局：由判断条件触发，不同条件对应不同结局 */
export interface EndingDef {
  id: string;
  title: string;
  subtitle: string;
  narrative: string;
  accent: string;
}

/** 规则引擎返回的判定结果 */
export interface JudgmentResult {
  endingId: string;
  evidenceScore: number;
  passed: string[];
  failed: string[];
  reason: string;
}

/** 一次进入节点 / 作出选择的结果，便于 UI 与测试断言 */
export interface ActionResult {
  ok: boolean;
  message: string;
  awardedClue: string;
}
