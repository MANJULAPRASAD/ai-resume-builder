import 'dart:io';

void main() async {
  final dir = Directory('lib');
  final entities = await dir.list(recursive: true).toList();
  for (var entity in entities) {
    if (entity is File && entity.path.endsWith('.dart')) {
      var content = await entity.readAsString();
      bool changed = false;

      if (content.contains('withOpacity(')) {
        content = content.replaceAllMapped(
           RegExp(r'\.withOpacity\((.*?)\)'), 
           (match) => '.withValues(alpha: ${match.group(1)})'
        );
        changed = true;
      }

      if (content.contains('activeColor:')) {
        content = content.replaceAll('activeColor:', 'activeThumbColor:');
        changed = true;
      }

      if (content.contains('print(')) {
        // We will just do a basic replace for simple prints to debugPrint if we wanted to
        // but 'color.value' must be replaced too
      }

      if (changed) {
        await entity.writeAsString(content);
        print('Fixed \${entity.path}');
      }
    }
  }
}
