import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flow.dart';

class FlowState {
  const FlowState({
    this.flow,
    this.currentStepIndex = 0,
  });

  final PoojaFlow? flow;
  final int currentStepIndex;

  String? get currentChantId {
    final steps = flow?.steps;
    if (steps == null ||
        currentStepIndex < 0 ||
        currentStepIndex >= steps.length) {
      return null;
    }
    return steps[currentStepIndex];
  }

  bool get hasNextStep {
    final steps = flow?.steps;
    if (steps == null) return false;
    return currentStepIndex + 1 < steps.length;
  }

  FlowState copyWith({
    PoojaFlow? flow,
    int? currentStepIndex,
  }) {
    return FlowState(
      flow: flow ?? this.flow,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
    );
  }
}

class FlowController extends StateNotifier<FlowState> {
  FlowController() : super(const FlowState());

  void startFlow(PoojaFlow flow, {int initialStep = 0}) {
    final clamped =
        flow.steps.isEmpty ? 0 : initialStep.clamp(0, flow.steps.length - 1);
    state = FlowState(flow: flow, currentStepIndex: clamped);
  }

  void setStep(int index) {
    final steps = state.flow?.steps;
    if (steps == null || steps.isEmpty) return;
    state = state.copyWith(currentStepIndex: index.clamp(0, steps.length - 1));
  }

  bool advanceStep() {
    if (!state.hasNextStep) return false;
    state = state.copyWith(currentStepIndex: state.currentStepIndex + 1);
    return true;
  }
}

final flowProvider = StateNotifierProvider<FlowController, FlowState>((ref) {
  return FlowController();
});
