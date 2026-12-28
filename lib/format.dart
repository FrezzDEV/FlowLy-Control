String _two(int v) => '$v'.padLeft(2, '0');

String hm(DateTime? t) => t == null ? '—' : '${_two(t.hour)}:${_two(t.minute)}';
String hms(DateTime? t) => t == null ? '—' : '${hm(t)}:${_two(t.second)}';
String date(DateTime? t) => t == null ? '—' : '${_two(t.day)}.${_two(t.month)}.${t.year}';
String when(DateTime? t) => t == null ? '—' : '${_two(t.day)}.${_two(t.month)} ${hm(t)}';

String number(int? v) {
  if (v == null) return '—';
  return '$v'.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}\u00a0');
}
