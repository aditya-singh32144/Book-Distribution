import '../../../core/constants/book_counting.dart';
import '../domain/catalog_book.dart';

/// Exact book catalog seed for a centre.
/// Deterministic IDs ensure running the seed twice is idempotent.
abstract final class CatalogSeed {
  static const List<({String en, String hi})> mediumPairs = [
    (
      en: 'Basics of Bhagavad-gita',
      hi: 'भगवद्गीता की मूलभूत शिक्षाएँ',
    ),
    (
      en: 'Beyond Illusion and Doubt',
      hi: 'मोह तथा संशय से परे',
    ),
    (
      en: 'Chanting Hare Krishna',
      hi: 'हरे कृष्ण कीर्तन',
    ),
    (
      en: 'Finding Our Lost Happiness',
      hi: 'हमारी खोई हुई खुशी की खोज',
    ),
    (
      en: 'Jaya Jagannatha',
      hi: 'जय जगन्नाथ',
    ),
    (
      en: 'The Journey of Self-Discovery',
      hi: 'आत्मा का प्रवास',
    ),
    (
      en: 'The Laws of Nature',
      hi: 'प्रकृति के नियम',
    ),
    (
      en: 'Life Comes from Life',
      hi: 'जीवन का स्रोत जीवन',
    ),
    (
      en: 'Light of the Bhagavata',
      hi: 'श्रीमद्भागवत का प्रकाश',
    ),
    (
      en: 'Narada Bhakti Sutra',
      hi: 'नारद भक्ति सूत्र',
    ),
    (
      en: 'The Path of Perfection',
      hi: 'योग पथ',
    ),
    (
      en: 'Renunciation Through Wisdom',
      hi: 'ज्ञान द्वारा वैराग्य',
    ),
    (
      en: 'A Second Chance',
      hi: 'मृत्यु की पराजय',
    ),
    (
      en: 'Selected Verses from Vedic Scriptures',
      hi: 'वैदिक शास्त्रों से चुने हुए श्लोक',
    ),
    (
      en: 'Songs of the Vaishnava Acharyas',
      hi: 'वैष्णव आचार्यों के गीत',
    ),
    (
      en: 'Sri Brihad-Bhagavatamrita',
      hi: 'श्री बृहद् भागवतामृत',
    ),
    (
      en: 'Stories from the Puranas',
      hi: 'पुराणों की कथाएँ',
    ),
    (
      en: 'The Quest of Enlightenment',
      hi: 'ज्ञान की खोज',
    ),
    (
      en: 'Words of Wisdom from the Puranas',
      hi: 'पुराणों से ज्ञानवर्धक उपदेश',
    ),
  ];

  static const List<String> smallEnglishTitles = [
    'Beyond Birth and Death',
    'Bhakti - The Art of Eternal Love',
    'Sri Brahma-Samhita',
    'Chant and Be Happy',
    'Civilization and Transcendence',
    'Coming Back',
    'Consciousness: The Missing Link',
    'Easy Journey to Other Planets',
    'Elevation to Krishna Consciousness',
    'Introduction to Bhagavad-gita',
    'Krishna, The Reservoir of Pleasure',
    'The Matchless Gift',
    'Meditation - Finding the Supersoul Within',
    'Message of Godhead',
    'Modern Times in Vedic Perspective',
    'Nectar of Instruction',
    'On the Way to Krishna',
    'Perfect Questions, Perfect Answers',
    'The Perfection of Yoga',
    'Raja-Vidya: The King of Knowledge',
    'Spiritual Yoga',
    'Sri Isopanisad',
    'Teachings of Prahlada Maharaja',
    'The Topmost Yoga System',
  ];

  static const List<String> smallHindiTitles = [
    'जन्म मृत्यु से परे',
    'श्री ब्रह्म संहिता',
    'हरिनाम जाप की महिमा',
    'अध्यात्म और इक्कीसवीं सदी',
    'पुनरागमन',
    'अन्य ग्रहों की सुगम यात्रा',
    'कृष्णभावनामृत की प्राप्ति',
    'गीता सार',
    'रसराज श्रीकृष्ण',
    'कृष्णभावनामृत का अनुपम उपहार',
    'कर्मयोग',
    'कृष्ण की ओर',
    'पूर्ण प्रश्न पूर्ण उत्तर',
    'योग की पूर्णता',
    'राजविद्या',
    'आध्यात्मिक योग',
    'श्री ईशोपनिषद',
    'प्रह्लाद महाराज का दिव्य उपदेश',
    'सर्वोत्तम योग पद्धति',
    'उपदेशामृत',
  ];

  /// Builds the full 86-book catalog for [centreId] with deterministic IDs.
  static List<CatalogBook> buildForCentre(String centreId) {
    final books = <CatalogBook>[];
    var sort = 1;

    // Maha Big (2)
    books.add(
      CatalogBook(
        id: '${centreId}_sb_canto1',
        centreId: centreId,
        category: BookCategory.mahaBig,
        titleEn: 'Srimad Bhagavatam - 1st Canto only',
        titleHi: 'Srimad Bhagavatam - 1st Canto only',
        language: CatalogLanguage.none,
        booksPerUnit: 1,
        code: 'sb_canto1',
        sortOrder: sort++,
        active: true,
      ),
    );
    books.add(
      CatalogBook(
        id: '${centreId}_sb_set',
        centreId: centreId,
        category: BookCategory.mahaBig,
        titleEn: 'Srimad Bhagavatam - Full Set (18 books)',
        titleHi: 'Srimad Bhagavatam - Full Set (18 books)',
        language: CatalogLanguage.none,
        booksPerUnit: 18,
        code: 'sb_set',
        sortOrder: sort++,
        active: true,
      ),
    );

    // Big (2)
    books.add(
      CatalogBook(
        id: '${centreId}_bg',
        centreId: centreId,
        category: BookCategory.big,
        titleEn: 'Bhagavad-gita As It Is',
        titleHi: 'Bhagavad-gita As It Is',
        language: CatalogLanguage.none,
        booksPerUnit: 1,
        code: 'bg',
        sortOrder: sort++,
        active: true,
      ),
    );
    books.add(
      CatalogBook(
        id: '${centreId}_kb',
        centreId: centreId,
        category: BookCategory.big,
        titleEn: 'Krishna Book',
        titleHi: 'Krishna Book',
        language: CatalogLanguage.none,
        booksPerUnit: 1,
        code: 'kb',
        sortOrder: sort++,
        active: true,
      ),
    );

    // Medium: 19 English + 19 Hindi
    for (var i = 0; i < mediumPairs.length; i++) {
      final num = (i + 1).toString().padLeft(2, '0');
      final pair = mediumPairs[i];
      books.add(
        CatalogBook(
          id: '${centreId}_med_en_$num',
          centreId: centreId,
          category: BookCategory.medium,
          titleEn: pair.en,
          titleHi: null,
          language: CatalogLanguage.en,
          booksPerUnit: 1,
          code: null,
          sortOrder: sort++,
          active: true,
        ),
      );
      books.add(
        CatalogBook(
          id: '${centreId}_med_hi_$num',
          centreId: centreId,
          category: BookCategory.medium,
          titleEn: null,
          titleHi: pair.hi,
          language: CatalogLanguage.hi,
          booksPerUnit: 1,
          code: null,
          sortOrder: sort++,
          active: true,
        ),
      );
    }

    // Small English: 24 titles
    for (var i = 0; i < smallEnglishTitles.length; i++) {
      final num = (i + 1).toString().padLeft(2, '0');
      books.add(
        CatalogBook(
          id: '${centreId}_sml_en_$num',
          centreId: centreId,
          category: BookCategory.small,
          titleEn: smallEnglishTitles[i],
          titleHi: null,
          language: CatalogLanguage.en,
          booksPerUnit: 1,
          code: null,
          sortOrder: sort++,
          active: true,
        ),
      );
    }

    // Small Hindi: 20 titles
    for (var i = 0; i < smallHindiTitles.length; i++) {
      final num = (i + 1).toString().padLeft(2, '0');
      books.add(
        CatalogBook(
          id: '${centreId}_sml_hi_$num',
          centreId: centreId,
          category: BookCategory.small,
          titleEn: null,
          titleHi: smallHindiTitles[i],
          language: CatalogLanguage.hi,
          booksPerUnit: 1,
          code: null,
          sortOrder: sort++,
          active: true,
        ),
      );
    }

    return books;
  }
}

