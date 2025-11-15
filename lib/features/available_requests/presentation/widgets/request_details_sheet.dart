import 'package:flutter/material.dart';

Map<String, dynamic> _toMap(dynamic o) {
  if (o == null) return <String, dynamic>{};
  if (o is Map<String, dynamic>) return o;
  try {
    final m = (o as dynamic).toJson();
    if (m is Map) return Map<String, dynamic>.from(m as Map);
  } catch (_) {}
  return <String, dynamic>{};
}

dynamic _readPath(Map<String, dynamic> m, List<String> path) {
  dynamic cur = m;
  for (final k in path) {
    if (cur is Map && cur.containsKey(k)) {
      cur = cur[k];
    } else {
      return null;
    }
  }
  return cur;
}

dynamic _pickAny(Map<String, dynamic> m, List<List<String>> paths) {
  for (final p in paths) {
    final v = _readPath(m, p);
    if (v != null) return v;
  }
  return null;
}

String _asString(dynamic v, {String fallback = '—'}) {
  if (v == null) return fallback;
  if (v is String) return v.trim().isEmpty ? fallback : v.trim();
  if (v is num) return v.toString();
  if (v is bool) return v ? 'true' : 'false';
  if (v is List) {
    final s = v.map((e) => _asString(e, fallback: '')).where((e) => e.isNotEmpty).join(', ');
    return s.isEmpty ? fallback : s;
  }
  return fallback;
}

num? _asNum(dynamic v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v);
  return null;
}

bool _isFixed(dynamic v) {
  if (v is bool) return v;
  final s = _asString(v, fallback: '').toLowerCase();
  if (s.contains('fix')) return true;
  if (['hourly', 'per_hour', '/hr'].any(s.contains)) return false;
  return false;
}

/// تسطيح JSON لعرض كل التفاصيل
Map<String, String> _flatten(dynamic value, {String prefix = ''}) {
  final out = <String, String>{};
  void walk(dynamic v, String pfx) {
    if (v is Map) {
      v.forEach((k, vv) => walk(vv, pfx.isEmpty ? '$k' : '$pfx.$k'));
    } else if (v is List) {
      for (var i = 0; i < v.length; i++) {
        walk(v[i], '$pfx[$i]');
      }
    } else {
      out[pfx] = _asString(v);
    }
  }
  walk(value, prefix);
  return out;
}

String _labelize(String key) {
  final noIdx = key.replaceAllMapped(RegExp(r'\[(\d+)\]'), (m) => ' #${m[1]}');
  final parts = noIdx.split('.');
  return parts.map((p) {
    return p
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
        .replaceFirstMapped(RegExp(r'^[a-z]'), (m) => m[0]!.toUpperCase());
  }).join(' • ');
}

class RequestDetailsSheet extends StatelessWidget {
  const RequestDetailsSheet({super.key, required this.request});
  final dynamic request;

  @override
  Widget build(BuildContext context) {
    final m = _toMap(request);

    final title = _asString(_pickAny(m, [
      ['title'], ['name'], ['subject']
    ]), fallback: 'Untitled');

    // ميزانية بصياغة جميلة
    final minB = _asNum(_pickAny(m, [['budget','min'],['budget','from'],['minBudget'],['price_min']]));
    final maxB = _asNum(_pickAny(m, [['budget','max'],['budget','to'],['maxBudget'],['price_max']]));
    final singleB = _asNum(_pickAny(m, [['budget','value'],['budget'],['price']]));
    final bType = _pickAny(m, [['budget','type'],['budgetType'],['type']]);
    final isFixed = _isFixed(bType) || (maxB == null && singleB != null);

    String budgetText;
    if (minB != null && maxB != null) {
      budgetText = '\$${minB.toStringAsFixed(2)} - \$${maxB.toStringAsFixed(2)} ${isFixed ? '' : '/hr'}';
    } else if (singleB != null) {
      budgetText = '\$${singleB.toStringAsFixed(2)} ${isFixed ? '(Fixed)' : '/hr'}';
    } else if (minB != null) {
      budgetText = '\$${minB.toStringAsFixed(2)} ${isFixed ? '(Fixed)' : ''}';
    } else {
      budgetText = '\$0.00';
    }

    // باقي التفاصيل كلها
    final flat = _flatten(m);
    final entries = flat.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50, height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Budget: $budgetText',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Divider(height: 1, color: Colors.grey.shade200),
              const SizedBox(height: 8),

              // جدول جميع المفاتيح والقيم
              ...entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 160, child: Text(_labelize(e.key),
                        style: const TextStyle(fontWeight: FontWeight.w600))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.value.isEmpty ? '—' : e.value)),
                  ],
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
