import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The moment "this month" is counted from. Invalidated when the app comes
/// back, as it can stay in memory across a change of month.
final nowProvider = Provider<DateTime>((ref) => DateTime.now());
