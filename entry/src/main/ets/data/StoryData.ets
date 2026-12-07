/**
 * StoryData.ets
 * 剧情数据层：3 个场景、14 个事件节点、6 条线索、3 名嫌疑人、2 个结局。
 * 这一层只描述"世界是什么样"，不做任何判断，规则全部交给 RuleEngine。
 */
import { ChoiceDef, ClueDef, EndingDef, EventNode, SceneDef, SuspectDef } from '../model/GameTypes';

export const START_NODE: string = 'N01';
export const JUDGE_NODE: string = 'N14';
export const ENDING_TRUTH: string = 'E1';
export const ENDING_MISTAKE: string = 'E2';

export const FLAG_ACCEPTED: string = 'accepted';
export const FLAG_HESITATE: string = 'hesitate';
export const FLAG_PRESSURE_ZHOU: string = 'pressureZhou';
export const FLAG_CALM_ZHOU: string = 'calmZhou';
export const FLAG_TRUST_ZHOU: string = 'trustZhou';
export const FLAG_LIN_EVADE: string = 'linEvade';
export const FLAG_KNEW_ALTER: string = 'knewAlter';

export const SCENES: SceneDef[] = [
  { id: 'S1', name: '图书馆旧馆', subtitle: '闭架书库 · 案发现场', accent: '#7C9CBF', order: 1 },
  { id: 'S2', name: '实验楼三层', subtitle: '材料实验室 · 门禁与监控', accent: '#C0A16B', order: 2 },
  { id: 'S3', name: '学生活动中心', subtitle: '402 社团办公室 · 人证', accent: '#9B8AA6', order: 3 }
];

export const CLUES: ClueDef[] = [
  {
    id: 'C1',
    name: '闭馆值班表',
    sceneId: 'S1',
    tag: '时间线',
    summary: '失踪当夜的旧馆值班人被涂改，原值班人是林越。',
    detail: '硬壳值班表记录：失踪当夜 22:00 至次日 6:00 的签名是"周叙"，但该行有明显刮擦痕迹，' +
      '底下一层纸透出原来的名字"林越"。涂改发生在失踪前两小时。'
  },
  {
    id: 'C2',
    name: '借阅机残页',
    sceneId: 'S1',
    tag: '书面证据',
    summary: '记录本以“内部调阅”名义被借出，签名栏被撕去。',
    detail: '调阅单残页显示：借出方式为"内部调阅"，归还时间栏空白，时间戳 22:47；' +
      '签名栏被整齐撕去，残留一个"林"字起笔。按档案室规定，内部调阅需两人签字。'
  },
  {
    id: 'C3',
    name: '三层门禁日志',
    sceneId: 'S2',
    tag: '时间线',
    summary: '23:41 学生卡尾号 0417 进入实验室，00:12 离开。',
    detail: '门禁日志：23:41 学生卡尾号 0417 刷卡进入材料实验室，00:12 离开。' +
      '0417 与研究生林越的学生卡编号一致；同一时段没有其他卡进入记录。'
  },
  {
    id: 'C4',
    name: '监控缺失段',
    sceneId: 'S2',
    tag: '影像证据',
    summary: '走廊监控在 23:44—23:52 之间缺失 8 分钟。',
    detail: '三层走廊监控在 23:44 至 23:52 之间整段缺失，前后画面正常。' +
      '缺失段恰好覆盖记录本可能被带离实验楼的时间窗口。'
  },
  {
    id: 'C5',
    name: '工作台鞋印',
    sceneId: 'S2',
    tag: '物证',
    summary: '42 码男鞋，右鞋底外侧有三角形钉痕修补。',
    detail: '材料实验室工作台下方提取的鞋印拓片：42 码男鞋，右鞋底外侧有一处三角形钉痕修补。' +
      '与周叙常年穿的那双旧劳保鞋特征吻合，鞋印朝向实验室后门。'
  },
  {
    id: 'C6',
    name: '匿名便签',
    sceneId: 'S3',
    tag: '书面证据',
    summary: '打印便签写“23:50 之前他一直在馆里”，背面手写签名与残页一致。',
    detail: '活动中心 402 抽屉里的便签：正文为打印体"别查了，23:50 之前他一直在馆里"；' +
      '背面有一行手写签名，运笔与借阅残页的"林"字残笔一致。便签纸与社团办公室的打印纸同批次。'
  }
];

export const SUSPECTS: SuspectDef[] = [
  { id: 'zhou', name: '周叙', role: '材料实验室实验员 · 旧馆夜班', desc: '在实验楼工作六年，熟悉门禁与监控系统，失踪当夜被登记为旧馆值班人。' },
  { id: 'lin', name: '林越', role: '材料学院研究生', desc: '《启明计划》数据复现课题的负责人，学生卡尾号 0417，案发后在旧馆自习。' },
  { id: 'su', name: '苏棠', role: '学生会档案干事 · 举报人', desc: '第一个报告展柜异常的人，保管着社团办公室钥匙与展柜备用钥匙。' }
];

export const ENDINGS: EndingDef[] = [
  {
    id: ENDING_TRUTH,
    title: '档案归还',
    subtitle: '真相结局',
    accent: '#7C9CBF',
    narrative: '你把借阅残页、门禁日志与匿名便签并排铺在会议桌上。林越终于承认：为了赶上课题结题，' +
      '他用内部调阅的名义取走记录本，又请周叙替他在值班表上签字、清掉 8 分钟监控。' +
      '记录本在第二天清晨由档案室收回，《启明计划》的原始数据被要求重新核验。' +
      '散场时旧馆的应急灯灭了，但这一次，档案柜是空的、也是干净的。'
  },
  {
    id: ENDING_MISTAKE,
    title: '雾未散',
    subtitle: '悬案结局',
    accent: '#8C8C8C',
    narrative: '你的指认没能站住脚：证据之间留着缺口，被指认的人只用了两句话就推翻了你。' +
      '调查在一周后被叫停，记录本再也没有出现在展柜里。' +
      '你留下了一份没人愿意签字的调查笔记，扉页上写着"23:41"——那是唯一没有被解释的时间。'
  }
];

/** 选项工厂：未填写的字段统一给空串，避免后续判空分支散落各处 */
function choice(id: string, label: string, hint: string, nextNodeId: string,
  addClue: string, setFlag: string, requiresClue: string, blockedHint: string,
  requiresFlag: string = ''): ChoiceDef {
  const def: ChoiceDef = {
    id: id,
    label: label,
    hint: hint,
    nextNodeId: nextNodeId,
    addClue: addClue,
    setFlag: setFlag,
    requiresClue: requiresClue,
    requiresFlag: requiresFlag,
    blockedHint: blockedHint
  };
  return def;
}

function node(id: string, sceneId: string, title: string, place: string, narrative: string,
  requires: string[], awardClue: string, awardBlockedFlag: string, blockedNarrative: string,
  choices: ChoiceDef[], isJudgment: boolean): EventNode {
  const def: EventNode = {
    id: id,
    sceneId: sceneId,
    title: title,
    place: place,
    narrative: narrative,
    requires: requires,
    awardClue: awardClue,
    awardBlockedFlag: awardBlockedFlag,
    blockedNarrative: blockedNarrative,
    choices: choices,
    isJudgment: isJudgment
  };
  return def;
}

export const NODES: EventNode[] = [
  node('N01', 'S1', '匿名短信', '宿舍楼 · 走廊',
    '晚自习散场后，你在走廊里收到一条陌生号码的短信："校史馆《启明计划记录本》不见了，展柜是空的。' +
      '今晚十点，旧馆闭架书库，我只等一个人。"短信末尾没有署名，只有一个被雨水洇开的墨点。',
    [], '', '', '',
    [
      choice('C01', '接受调查，十点去旧馆', '正式接下这桩委托，调查开始', 'N02', '', FLAG_ACCEPTED, '', ''),
      choice('C02', '先去找辅导员问一句，再去', '保守开局：留下"犹豫"痕迹，稍后与周叙对话时多一条选项', 'N02', '', FLAG_HESITATE, '', '')
    ], false),

  node('N02', 'S1', '闭架书库现场', '图书馆旧馆 · 二层',
    '十点的旧馆只亮着一盏应急灯。展柜玻璃完好，锁没有被撬，柜内的绒布却空出一块长方形的痕迹——' +
      '记录本是被"取走"而不是被"砸开"的。地上有一道浅淡的拖痕，从展柜一直延伸到书库后门。',
    [], '', '', '',
    [
      choice('C03', '检查借阅机', '打印口似乎卡着东西', 'N03', '', '', '', ''),
      choice('C04', '询问值班老师', '值班室还亮着灯', 'N04', '', '', '', ''),
      choice('C05', '顺着拖痕走到后门', '后门的门禁是独立供电的', 'N05', '', '', '', '')
    ], false),

  node('N03', 'S1', '借阅机残页', '图书馆旧馆 · 借阅台',
    '借阅机的打印口卡着半张调阅单。记录本以"内部调阅"的名义被登记借出，归还时间栏空着；' +
      '签名栏被整齐撕去，只剩一个"林"字的起笔和 22:47 的时间戳。',
    [], 'C2', '', '',
    [choice('C06', '收进档案袋，回到书库', '获得线索：借阅机残页', 'N02', '', '', '', '')], false),

  node('N04', 'S1', '值班室的值班表', '图书馆旧馆 · 值班室',
    '值班老师傅翻出一本硬壳值班表：失踪当夜 22:00 到次日 6:00 的签名是"周叙"。' +
      '但他用指甲刮了刮表页："这一行原来不是他，是被划掉改上去的。"',
    [], 'C1', '', '',
    [
      choice('C07', '追问：原来写的是谁？', '老师傅犹豫了几秒才说出名字', 'N02', '', FLAG_KNEW_ALTER, '', ''),
      choice('C08', '先记下值班表，别惊动他', '获得线索：闭馆值班表', 'N02', '', '', '', '')
    ], false),

  node('N05', 'S1', '后门与拖痕', '图书馆旧馆 · 后门',
    '后门的门磁记录只到 22:40，之后再也没有开合信号，但门框上的灰被蹭掉了一层。' +
      '拖痕在这里断掉——说明东西不是从后门出去的，而是被人抱着走回了前厅。',
    [], '', '', '',
    [choice('C09', '回到展柜前重新看一遍', '拖痕方向与直觉相反', 'N02', '', '', '', '')], false),

  node('N06', 'S2', '三层门禁日志', '实验楼三层 · 门禁主机',
    '有了值班表上的名字，安保科愿意让你看一眼门禁日志：23:41，学生卡尾号 0417 刷卡进入材料实验室，' +
      '00:12 离开。这一段时间里，没有第二张卡进过这扇门。',
    ['C1'], 'C3', '', '',
    [choice('C10', '去找当晚在楼里的周叙', '他应该还没下班', 'N07', '', '', '', '')], false),

  node('N07', 'S2', '与周叙对质', '实验楼三层 · 休息区',
    '周叙坐在休息区的长椅上，手边放着一双旧劳保鞋。他没有否认自己在旧馆值班，' +
      '只是反复强调"记录本的事跟我没关系"。你注意到他一直把手插在口袋里，没有拿出来过。',
    ['C1'], '', '', '',
    [
      choice('C11', '当场逼问：值班表上的字是你改的吧', '强硬路线：周叙会立刻清理现场', 'N08', '', FLAG_PRESSURE_ZHOU, '', ''),
      choice('C12', '先安抚，说明自己只是学生记者', '缓和路线：周叙愿意指个方向', 'N08', '', FLAG_CALM_ZHOU, '', ''),
      choice('C13', '坦白：我其实犹豫过要不要来', '仅"犹豫"开局可选，换取他的信任', 'N08', '', FLAG_TRUST_ZHOU, '', '需要"犹豫"开局才能选择', 'hesitate')
    ], false),

  node('N08', 'S2', '走廊监控回放', '实验楼三层 · 监控室',
    '监控回放只有一条时间轴：23:44 到 23:52 之间整段空白，前后画面却都正常。' +
      '缺失的 8 分钟，刚好覆盖记录本被带离实验楼的时间窗口。',
    ['C3'], 'C4', FLAG_PRESSURE_ZHOU,
    '监控硬盘在你到之前被格式化了。屏幕上是干净的空白轨道，连时间戳都被重置过——' +
      '你只确认了"有一段被删掉"，却拿不到那 8 分钟的画面。',
    [choice('C14', '去工作台看看', '鞋印也许还在', 'N09', '', '', '', '')], false),

  node('N09', 'S2', '工作台下的鞋印', '实验楼三层 · 材料实验室',
    '工作台下方有一枚半干的鞋印，右鞋底外侧带着三角形钉痕修补，尺码 42，鞋尖朝着实验室后门。' +
      '你用透明胶片把它拓了下来。',
    ['C3'], 'C5', FLAG_PRESSURE_ZHOU,
    '工作台被彻底冲洗过，地面只剩下拖把留下的水痕。你想找的鞋印已经不在了——' +
      '逼问换来的，是对方抢在你前面清理现场。',
    [choice('C15', '去活动中心找林越', '他的卡在 23:41 刷过门禁', 'N10', '', '', '', '')], false),

  node('N10', 'S3', '402 的门', '学生活动中心 · 402',
    '活动中心 402 是社团办公室，门虚掩着，桌上摊着一叠打印纸。' +
      '窗台的绿植后面有一个半开的抽屉，抽屉锁扣是坏的。',
    ['C4'], '', '', '',
    [
      choice('C16', '拉开抽屉', '抽屉里有东西', 'N11', '', '', '', ''),
      choice('C17', '先找林越谈', '他就在楼下的自习区', 'N12', '', '', '', ''),
      choice('C18', '找举报人苏棠', '她保管着备用钥匙', 'N13', '', '', '', '')
    ], false),

  node('N11', 'S3', '抽屉里的便签', '学生活动中心 · 402',
    '抽屉最底下压着一张便签："别查了，23:50 之前他一直在馆里"。' +
      '正文是打印体，背面却有一行手写签名——那笔运笔，和借阅残页上残留的"林"字一模一样。',
    ['C4'], 'C6', '', '',
    [choice('C19', '把便签收好，回到 402 门口', '获得线索：匿名便签', 'N10', '', '', '', '')], false),

  node('N12', 'S3', '与林越对话', '学生活动中心 · 自习区',
    '林越坚持自己 23:50 之前一直在旧馆自习，"根本没去过实验楼"。' +
      '但你只是随口提了一句"23:41"，他立刻改口成"23:14"，随后拒绝出示手机和调阅单。',
    ['C2', 'C3'], '', '', '',
    [choice('C20', '不拆穿，先记下他的口误', '获得标记：林越回避行踪', 'N10', '', FLAG_LIN_EVADE, '', '')], false),

  node('N13', 'S3', '与苏棠对话', '学生活动中心 · 档案角',
    '苏棠是举报人，也是保管展柜备用钥匙的人。她承认展柜钥匙一共三把：她自己、周叙、档案室。' +
      '她还提醒你："内部调阅必须两个人签字，一个人签的调阅单，本身就是问题。"',
    ['C4'], '', '', '',
    [choice('C21', '回到 402 继续查', '线索链快合上了', 'N10', '', '', '', '')], false),

  node('N14', 'S3', '线索板推理', '学生活动中心 · 402',
    '线索板被你铺满了整张桌子。时间线、门禁、便签、鞋印，所有东西都指向同一个夜晚。' +
      '现在只剩最后一步：指认谁取走了记录本，并为这个判断给出证据。',
    ['C2', 'C3'], '', '', '',
    [choice('C22', '开始指认', '进入推理验证与最终判断', '', '', '', '', '')], true)
];

export function findNode(nodeId: string): EventNode | undefined {
  for (let i = 0; i < NODES.length; i++) {
    if (NODES[i].id === nodeId) {
      return NODES[i];
    }
  }
  return undefined;
}

export function findClue(clueId: string): ClueDef | undefined {
  for (let i = 0; i < CLUES.length; i++) {
    if (CLUES[i].id === clueId) {
      return CLUES[i];
    }
  }
  return undefined;
}

export function findEnding(endingId: string): EndingDef | undefined {
  for (let i = 0; i < ENDINGS.length; i++) {
    if (ENDINGS[i].id === endingId) {
      return ENDINGS[i];
    }
  }
  return undefined;
}

export function findScene(sceneId: string): SceneDef | undefined {
  for (let i = 0; i < SCENES.length; i++) {
    if (SCENES[i].id === sceneId) {
      return SCENES[i];
    }
  }
  return undefined;
}

export function nodesOfScene(sceneId: string): EventNode[] {
  const list: EventNode[] = [];
  for (let i = 0; i < NODES.length; i++) {
    if (NODES[i].sceneId === sceneId) {
      list.push(NODES[i]);
    }
  }
  return list;
}

export const CLUE_TOTAL: number = CLUES.length;
