import 'dart:math' as math;

import 'package:infrastructure/ocr/ocr_line.dart';

class _Blk {
  _Blk(this.lines, this.l, this.t, this.r, this.b);
  final List<OcrLine> lines;
  final double l, t, r, b;
}

/// Turns recognized lines (with positions) into readable text:
/// groups them into blocks, orders the blocks (columns) and joins rows.
class OcrTextLayout {
  OcrTextLayout._();

  static String compose(List<OcrLine> lines) {
    if (lines.isEmpty) return '';

    final hs = lines.map((l) => l.textHeight).toList()..sort();
    final medH = hs[hs.length ~/ 2];

    final blocks = _groupBlocks(lines, medH);
    final ordered = _orderBlocks(blocks, medH);

    final out = <String>[];
    for (final blk in ordered) {
      out.addAll(_blockToRows(blk.lines, medH));
      out.add('');
    }
    return out.join('\n').trim();
  }

  static List<_Blk> _groupBlocks(List<OcrLine> lines, double medH) {
    final n = lines.length;
    final parent = List<int>.generate(n, (i) => i);
    int find(int x) {
      while (parent[x] != x) {
        parent[x] = parent[parent[x]];
        x = parent[x];
      }
      return x;
    }

    void union(int a, int b) {
      final ra = find(a), rb = find(b);
      if (ra != rb) parent[ra] = rb;
    }

    double cyAt(OcrLine l, double x) =>
        (l.top + l.bottom) / 2 + l.slope * (x - (l.left + l.right) / 2);

    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        final a = lines[i], b = lines[j];
        final h = math.max(a.textHeight, b.textHeight);
        final overlap = math.min(a.right, b.right) - math.max(a.left, b.left);
        final minW = math.min(a.right - a.left, b.right - b.left);

        final bcx = (b.left + b.right) / 2;
        final bcy = (b.top + b.bottom) / 2;
        final dyRow = (bcy - cyAt(a, bcx)).abs();

        if (dyRow < h * 0.5 && -overlap < medH * 1.0) {
          union(i, j);
          continue;
        }

        final dy = (bcy - (a.top + a.bottom) / 2).abs();
        if (dy < h * 2.3 && overlap > 0 && overlap >= minW * 0.25) {
          union(i, j);
        }
      }
    }

    final groups = <int, List<OcrLine>>{};
    for (var i = 0; i < n; i++) {
      groups.putIfAbsent(find(i), () => []).add(lines[i]);
    }
    return groups.values.map((g) {
      final l = g.map((e) => e.left).reduce(math.min);
      final t = g.map((e) => e.top).reduce(math.min);
      final r = g.map((e) => e.right).reduce(math.max);
      final b = g.map((e) => e.bottom).reduce(math.max);
      return _Blk(g, l, t, r, b);
    }).toList();
  }

  static List<_Blk> _orderBlocks(List<_Blk> blks, double medH) {
    if (blks.length <= 1) return blks;

    final h = _cutBlocks(blks, horizontal: true, shrink: medH * 0.1);
    if (h.length > 1) return h.expand((g) => _orderBlocks(g, medH)).toList();

    final v = _cutBlocks(blks, horizontal: false, shrink: medH * 0.15);
    if (v.length > 1) return v.expand((g) => _orderBlocks(g, medH)).toList();

    return [...blks]..sort((a, b) => a.t.compareTo(b.t));
  }

  static List<List<_Blk>> _cutBlocks(
    List<_Blk> blks, {
    required bool horizontal,
    required double shrink,
  }) {
    double s(_Blk b) => horizontal ? b.t + shrink : b.l + shrink;
    double e(_Blk b) => horizontal ? b.b - shrink : b.r - shrink;

    final sorted = [...blks]..sort((a, b) => s(a).compareTo(s(b)));
    final groups = <List<_Blk>>[
      [sorted.first]
    ];
    var curEnd = e(sorted.first);
    for (final x in sorted.skip(1)) {
      if (s(x) > curEnd) {
        groups.add([x]);
        curEnd = e(x);
      } else {
        groups.last.add(x);
        curEnd = math.max(curEnd, e(x));
      }
    }
    return groups;
  }

  static List<String> _blockToRows(List<OcrLine> lines, double medH) {
    final xc = lines.map((l) => (l.left + l.right) / 2).reduce((a, b) => a + b) /
        lines.length;

    double yAt(OcrLine l, double x) =>
        (l.top + l.bottom) / 2 + l.slope * (x - (l.left + l.right) / 2);

    final sorted = [...lines]..sort((a, b) => yAt(a, xc).compareTo(yAt(b, xc)));

    final rows = <List<OcrLine>>[];
    for (final l in sorted) {
      final cx = (l.left + l.right) / 2;
      final cy = (l.top + l.bottom) / 2;
      List<OcrLine>? target;
      for (final row in rows) {
        final ref = row.first;
        final tol = math.max(4.0, math.min(ref.textHeight, l.textHeight) * 0.5);
        if ((cy - yAt(ref, cx)).abs() < tol) {
          target = row;
          break;
        }
      }
      if (target == null) {
        rows.add([l]);
      } else {
        target.add(l);
      }
    }

    rows.sort((a, b) => yAt(a.first, xc).compareTo(yAt(b.first, xc)));

    return rows.map((r) {
      r.sort((a, b) => a.left.compareTo(b.left));
      final sb = StringBuffer(r.first.text);
      for (var k = 1; k < r.length; k++) {
        final gap = r[k].left - r[k - 1].right;
        sb.write(gap > medH * 1.5 ? '   ' : ' ');
        sb.write(r[k].text);
      }
      return sb.toString();
    }).toList();
  }
}