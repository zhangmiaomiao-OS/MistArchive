/**
 * RuleEngine.test.ets
 * 规则层单元测试：本地单元测试（DevEco Studio 的 Local Test），不依赖设备与 UI。
 * 覆盖正常流程、边界（重复/上限/门槛）与异常（未知节点、未知选项、损坏存档）。
 */
import { describe, it, expect } from '@ohos/hypium';
import { GameState, MAX_CLUE_COUNT } from '../main/ets/model/GameState';
import { RuleEngine } from '../main/ets/service/RuleEngine';

export default function ruleEngineTest() {
  describe('RuleEngineTest', () => {
    // 用例 1（正常）：门禁节点在拥有值班表线索后可以进入，并发放门禁日志
    it('enterNode_normal_awardsClue', 0, () => {
      const state: GameState = RuleEngine.newGame();
      state.addClue('C1');
      const result = RuleEngine.enterNode('N06', state);
      expect(result.ok).assertTrue();
      expect(state.currentNodeId).assertEqual('N06');
      expect(state.hasClue('C3')).assertTrue();
      expect(state.clueIds.length).assertEqual(2);
    });

    // 用例 2（正常）：五条件齐备时指认林越，进入真相结局
    it('judge_normal_truthEnding', 0, () => {
      const state: GameState = RuleEngine.newGame();
      state.addClue('C2');
      state.addClue('C3');
      state.addClue('C6');
      state.setFlag('linEvade');
      const result = RuleEngine.commitJudgment(state, 'lin');
      expect(result.endingId).assertEqual('E1');
      expect(result.evidenceScore).assertEqual(100);
      expect(state.evidenceScore).assertEqual(100);
      expect(state.judgePassed.length).assertEqual(5);
      expect(state.judgeFailed.length).assertEqual(0);
      expect(state.stage).assertEqual(4);
    });

    // 用例 3（边界）：线索已满 6 条时继续添加被拒绝，数量保持不变
    it('addClue_boundary_rejectWhenFull', 0, () => {
      const state: GameState = RuleEngine.newGame();
      state.addClue('C1');
      state.addClue('C2');
      state.addClue('C3');
      state.addClue('C4');
      state.addClue('C5');
      state.addClue('C6');
      const added: boolean = state.addClue('C7');
      expect(added).assertFalse();
      expect(state.clueIds.length).assertEqual(MAX_CLUE_COUNT);
    });

    // 用例 4（边界）：缺少前置线索时节点被锁，进入请求返回失败且状态不跳转
    it('enterNode_boundary_lockedWithoutClue', 0, () => {
      const state: GameState = RuleEngine.newGame();
      const result = RuleEngine.enterNode('N06', state);
      expect(result.ok).assertFalse();
      expect(state.currentNodeId).assertEqual('N01');
      expect(state.hasClue('C3')).assertFalse();
    });

    // 用例 5（边界）：逼问周叙后监控线索不再发放，后续节点的奖励被标记阻断
    it('enterNode_boundary_clueBlockedByFlag', 0, () => {
      const state: GameState = RuleEngine.newGame();
      state.addClue('C1');
      state.addClue('C3');
      state.setFlag('pressureZhou');
      const result = RuleEngine.enterNode('N08', state);
      expect(result.ok).assertTrue();
      expect(state.hasClue('C4')).assertFalse();
      expect(result.awardedClue).assertEqual('');
    });

    // 用例 6（异常）：未知节点 id 不会崩溃，返回失败结果
    it('enterNode_abnormal_unknownNode', 0, () => {
      const state: GameState = RuleEngine.newGame();
      const result = RuleEngine.enterNode('N99', state);
      expect(result.ok).assertFalse();
      expect(state.currentNodeId).assertEqual('N01');
    });

    // 用例 7（异常）：不存在的选项返回失败，线索与当前节点均不改变
    it('applyChoice_abnormal_unknownChoice', 0, () => {
      const state: GameState = RuleEngine.newGame();
      const result = RuleEngine.applyChoice('N01', 'C99', state);
      expect(result.ok).assertFalse();
      expect(state.clueIds.length).assertEqual(0);
      expect(state.currentNodeId).assertEqual('N01');
    });

    // 用例 8（异常）：损坏的存档文本反序列化返回 null，不抛出异常
    it('fromJson_abnormal_brokenText', 0, () => {
      const broken: GameState | null = GameState.fromJson('{"clueIds":');
      expect(broken === null).assertTrue();
      const valid: GameState | null = GameState.fromJson('{"currentNodeId":"N03","clueIds":["C2"]}');
      expect(valid === null).assertFalse();
      if (valid !== null) {
        expect(valid.currentNodeId).assertEqual('N03');
        expect(valid.clueIds.length).assertEqual(1);
      }
    });
  });
}
