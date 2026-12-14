import 'package:flutter_test/flutter_test.dart';
import 'package:herbscan/features/katalog/models/herb_item.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(initTestEnv);

  group('HerbBenefitItem', () {
    test('memparsing objek lengkap', () {
      final benefit = HerbBenefitItem.fromJson({
        'icon': 'fire',
        'name': 'Menghangatkan',
        'description': 'Menghangatkan badan',
      });

      expect(benefit.icon, 'fire');
      expect(benefit.name, 'Menghangatkan');
      expect(benefit.description, 'Menghangatkan badan');
    });

    test('memparsing format lama berupa string menjadi fallback', () {
      final benefit = HerbBenefitItem.fromJson('Antioksidan');

      expect(benefit.icon, 'sparkles');
      expect(benefit.name, 'Antioksidan');
      expect(benefit.description, '');
    });

    test('nilai null / map tanpa field tidak melempar error', () {
      final kosong = HerbBenefitItem.fromJson(null);
      expect(kosong.icon, 'sparkles');
      expect(kosong.name, '');
      expect(kosong.description, '');

      final sebagian = HerbBenefitItem.fromJson(<String, dynamic>{
        'name': 'Imunitas',
      });
      expect(sebagian.icon, '');
      expect(sebagian.name, 'Imunitas');
    });
  });

  group('HerbStepItem', () {
    test('memparsing step_number int maupun string', () {
      final a = HerbStepItem.fromJson({
        'step_number': 3,
        'name': 'Rebus',
        'description': 'Rebus 10 menit',
      });
      final b = HerbStepItem.fromJson({'step_number': '4', 'name': 'Saring'});
      final c = HerbStepItem.fromJson({'step_number': 'x'});

      expect(a.stepNumber, 3);
      expect(b.stepNumber, 4);
      expect(c.stepNumber, 1);
    });

    test('toJson memakai kunci step_number', () {
      const step = HerbStepItem(stepNumber: 2, name: 'Seduh', description: '');
      expect(step.toJson(), {
        'step_number': 2,
        'name': 'Seduh',
        'description': '',
      });
    });
  });

  group('HerbItem.fromJson', () {
    test('memparsing payload lengkap dari backend', () {
      final item = HerbItem.fromJson({
        'class_id': 'jahe',
        'name': 'Jahe',
        'latin_name': 'Zingiber officinale',
        'kategori_id': 'herbal',
        'family': 'Zingiberaceae',
        'description': 'Membantu meredakan batuk dan demam.',
        'tag': ['warung', '  ', null, ' EMpon '],
        'benefit': [
          {
            'icon': 'fire',
            'name': 'Menghangatkan',
            'description': 'Menghangatkan badan',
          },
          'Meningkatkan imunitas',
        ],
        'recommendation': {
          'name': 'Jahe hangat',
          'description': 'Minuman penghangat',
          'warning': 'Jangan berlebihan',
          'step': [
            {'step_number': 1, 'name': 'Kupas', 'description': 'Kupas jahe'},
            {'step_number': '2', 'name': 'Seduh', 'description': 'Seduh air'},
          ],
        },
        'youtube': 'https://youtube.com/watch?v=1',
        'image': 'jahe.jpg',
        'image_url': 'http://cdn.test/jahe.jpg',
        'scan_count': 12,
      });

      expect(item.id, 'jahe');
      expect(item.classId, 'jahe');
      expect(item.name, 'Jahe');
      expect(item.latinName, 'Zingiber officinale');
      expect(item.kategoriId, 'herbal');
      expect(item.family, 'Zingiberaceae');
      expect(item.tags, ['warung', 'EMpon']);
      expect(item.benefits, hasLength(2));
      expect(item.benefits.last.icon, 'sparkles');
      expect(item.benefitNames, ['Menghangatkan', 'Meningkatkan imunitas']);
      expect(item.recommendation?.name, 'Jahe hangat');
      expect(item.recommendation?.warning, 'Jangan berlebihan');
      expect(item.recommendation?.steps.map((s) => s.stepNumber), [1, 2]);
      expect(item.youtube, 'https://youtube.com/watch?v=1');
      expect(item.imageUrl, 'http://cdn.test/jahe.jpg');
      expect(item.scanCount, 12);
      expect(item.isHerbal, isTrue);
      expect(item.isBookmarked, isFalse);
      expect(item.categories, ['Semua', 'Imunitas', 'Batuk & Flu']);
    });

    test('menandai tanaman bukan herbal dari kategori_id', () {
      final item = HerbItem.fromJson(
        herbJson(
          id: 'bukan_herbal',
          name: 'Rumput liar',
          kategoriId: 'bukan_herbal',
        ),
      );

      expect(item.isHerbal, isFalse);
      expect(item.categories, ['Semua']);
    });

    test('is_herbal eksplisit menimpa kategori_id', () {
      final item = HerbItem.fromJson(
        herbJson(kategoriId: 'bukan_herbal', isHerbal: true),
      );

      expect(item.isHerbal, isTrue);
    });

    test('menurunkan imageUrl dari class_id bila URL eksplisit kosong', () {
      final item = HerbItem.fromJson(
        herbJson(id: 'kunyit', image: 'kunyit.png'),
      );

      expect(item.image, 'kunyit.png');
      expect(item.imageUrl, '$testBaseUrl/static/plants/kunyit.jpeg');
      expect(item.catalogImageUrl, '$testBaseUrl/static/plants/kunyit.jpeg');
    });

    test('memakai image sebagai fallback slug bila class_id kosong', () {
      final item = HerbItem.fromJson({
        'name': 'Sirih',
        'image': 'daun/sirih.png',
      });

      expect(item.id, '');
      expect(item.image, 'daun/sirih.png');
      expect(item.imageUrl, '$testBaseUrl/static/plants/sirih.jpeg');
      expect(item.catalogImageUrl, '$testBaseUrl/static/plants/sirih.jpeg');
    });

    test('catalogImageUrl mempertahankan URL absolut saat id kosong', () {
      final item = HerbItem.fromJson({
        'name': 'Sirih',
        'image': 'http://cdn.test/sirih.jpg',
      });

      expect(item.catalogImageUrl, 'http://cdn.test/sirih.jpg');
    });

    test('memakai default aman untuk payload minimal', () {
      final item = HerbItem.fromJson(const <String, dynamic>{});

      expect(item.id, '');
      expect(item.name, '');
      expect(item.latinName, '');
      expect(item.tags, isEmpty);
      expect(item.benefits, isEmpty);
      expect(item.recommendation, isNull);
      expect(item.isBookmarked, isFalse);
      expect(item.scanCount, 0);
      expect(item.categories, ['Semua']);
    });

    test('mendeteksi kategori filter dari tag, deskripsi, dan manfaat', () {
      final item = HerbItem.fromJson(
        herbJson(
          name: 'Sambiloto',
          tags: ['kolesterol', 'asam urat'],
          benefits: [
            {'name': 'Membantu diare', 'description': 'Meredakan maag'},
          ],
          description: 'Membantu penderita hipertensi dan gula darah.',
        ),
      );

      expect(
        item.categories,
        containsAll([
          'Semua',
          'Kolesterol',
          'Pencernaan',
          'Darah Tinggi',
          'Diabetes',
        ]),
      );
      expect(item.categories, isNot(contains('Batuk & Flu')));
    });
  });

  group('HerbItem.toJson / copyWith', () {
    test('round-trip toJson -> fromJson mempertahankan data penting', () {
      final asli = HerbItem.fromJson({
        ...herbJson(id: 'jahe', scanCount: 5),
        'description': 'Deskripsi jahe',
        'benefit': [
          {'icon': 'fire', 'name': 'Hangat', 'description': 'Menghangatkan'},
        ],
        'recommendation': {
          'name': 'Wedang',
          'description': 'Seduh',
          'warning': '-',
          'step': [
            {'step_number': 1, 'name': 'Kupas', 'description': '-'},
          ],
        },
      });

      final hasil = HerbItem.fromJson(asli.toJson());

      expect(hasil.id, asli.id);
      expect(hasil.name, asli.name);
      expect(hasil.latinName, asli.latinName);
      expect(hasil.kategoriId, asli.kategoriId);
      expect(hasil.description, asli.description);
      expect(hasil.tags, asli.tags);
      expect(hasil.benefitNames, asli.benefitNames);
      expect(hasil.recommendation?.toJson(), asli.recommendation?.toJson());
      expect(hasil.scanCount, asli.scanCount);
      expect(hasil.categories.toSet(), asli.categories.toSet());
    });

    test('copyWith hanya mengubah field yang diberikan', () {
      final asli = HerbItem.fromJson(herbJson(id: 'jahe', scanCount: 2));
      final hasil = asli.copyWith(isBookmarked: true, name: 'Jahe Merah');

      expect(hasil.isBookmarked, isTrue);
      expect(hasil.name, 'Jahe Merah');
      expect(hasil.id, 'jahe');
      expect(hasil.scanCount, 2);
      expect(asli.isBookmarked, isFalse);
    });

    test('toJson recommendation memakai kunci step', () {
      final item = HerbItem.fromJson({
        ...herbJson(),
        'recommendation': {
          'name': 'A',
          'description': 'B',
          'warning': 'C',
          'step': [
            {'step_number': 1, 'name': 'D', 'description': 'E'},
          ],
        },
      });

      final json = item.toJson();
      final rec = json['recommendation'] as Map<String, dynamic>;

      expect(rec['step'], hasLength(1));
      expect(json['class_id'], 'jahe');
      expect(json['id'], 'jahe');
    });
  });
}
