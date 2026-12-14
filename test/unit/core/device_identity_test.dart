import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/core/identity/device_id.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('membuat id berformat dev_ + 32 hex lalu menyimpannya', () async {
    final id = await DeviceIdentity.getOrCreate();

    expect(id, startsWith('dev_'));
    expect(id.length, 36);
    expect(RegExp(r'^dev_[0-9a-f]{32}$').hasMatch(id), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('herbscan_device_id'), id);
  });

  test('memakai ulang id yang sama pada pemanggilan berikutnya', () async {
    final pertama = await DeviceIdentity.getOrCreate();
    final kedua = await DeviceIdentity.getOrCreate();

    expect(kedua, pertama);
  });
}
