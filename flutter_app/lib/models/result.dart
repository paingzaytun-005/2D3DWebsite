class SetSnapshot {
  final double setIndex;
  final double setValue;
  final DateTime capturedAt;

  SetSnapshot({
    required this.setIndex,
    required this.setValue,
    required this.capturedAt,
  });

  factory SetSnapshot.fromJson(Map<String, dynamic> json) {
    return SetSnapshot(
      setIndex: (json['set_index'] as num).toDouble(),
      setValue: (json['set_value'] as num).toDouble(),
      capturedAt: DateTime.parse(json['captured_at'] as String),
    );
  }
}

class LotteryResult {
  final SetSnapshot snapshot;
  final String result2d;
  final String result3d;

  LotteryResult({
    required this.snapshot,
    required this.result2d,
    required this.result3d,
  });

  factory LotteryResult.fromJson(Map<String, dynamic> json) {
    return LotteryResult(
      snapshot: SetSnapshot.fromJson(json['snapshot'] as Map<String, dynamic>),
      result2d: json['result_2d'] as String,
      result3d: json['result_3d'] as String,
    );
  }
}
