import 'dart:developer' as developer;
import 'dart:math' as math;
import 'dart:typed_data';

/// Greedy CTC decoding of the recognition output.
class CtcDecoder {
  CtcDecoder(this._dict);

  final List<String> _dict;
  bool? _probOutput;

  int get classCount => _dict.length;

  /// Decodes the [timeSteps] x [classes] buffer starting at [base].
  /// Confidence is averaged over non-blank steps only.
  (String, double) decode(
    Float32List flat,
    int base,
    int timeSteps,
    int classes,
  ) {
    if (flat.isEmpty || _dict.isEmpty || timeSteps <= 0 || classes <= 0) {
      return ('', 0.0);
    }
    if (flat.length < base + timeSteps * classes) return ('', 0.0);

    if (_probOutput == null) {
      var sum = 0.0;
      var neg = false;
      for (var c = 0; c < classes; c++) {
        final v = flat[base + c];
        sum += v;
        if (v < 0) neg = true;
      }
      _probOutput = !neg && (sum - 1.0).abs() < 0.01;
      developer.log('Recognition output is softmax: $_probOutput',
          name: 'CtcDecoder');
    }
    final isProb = _probOutput!;

    final text = StringBuffer();
    var confSum = 0.0;
    var confN = 0;
    var previousIndex = -1;

    for (var t = 0; t < timeSteps; t++) {
      final offset = base + t * classes;

      var maxIndex = 0;
      var maxValue = flat[offset];
      for (var c = 1; c < classes; c++) {
        final value = flat[offset + c];
        if (value > maxValue) {
          maxValue = value;
          maxIndex = c;
        }
      }

      if (maxIndex != 0 &&
          maxIndex != previousIndex &&
          maxIndex < _dict.length) {
        double confidence;
        if (isProb) {
          confidence = maxValue;
        } else {
          var expSum = 0.0;
          for (var c = 0; c < classes; c++) {
            expSum += math.exp((flat[offset + c] - maxValue).clamp(-80.0, 0.0));
          }
          confidence = expSum > 0 ? 1.0 / expSum : 0.0;
        }
        text.write(_dict[maxIndex]);
        confSum += confidence;
        confN++;
      }
      previousIndex = maxIndex;
    }

    final result = text.toString().trim();
    if (result.isEmpty || confN == 0) return ('', 0.0);
    return (result, confSum / confN);
  }
}