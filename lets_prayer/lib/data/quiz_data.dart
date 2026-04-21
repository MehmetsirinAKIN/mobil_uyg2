// Quiz soruları verisi

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String? explanation;
  final String category; // 'namaz', 'abdest', 'dua'

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.explanation,
    required this.category,
  });
}

class QuizData {
  // Namaz adımları soruları
  static final List<QuizQuestion> namazQuestions = [
    QuizQuestion(
      question: 'Namazın ilk adımı nedir?',
      options: [
        'Kıyam',
        'Niyet',
        'Tekbir',
        'Rükû',
      ],
      correctAnswer: 1,
      explanation: 'Namazın ilk adımı niyet etmektir.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Kıyam pozisyonunda hangi dualar okunur?',
      options: [
        'Sadece Fâtiha',
        'Sübhâneke, Fâtiha ve kısa sure',
        'Sadece kısa sure',
        'Ettehiyyâtü',
      ],
      correctAnswer: 1,
      explanation: 'Kıyamda önce Sübhâneke, sonra Fâtiha ve bir kısa sure okunur.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Rükûda hangi dua okunur?',
      options: [
        'Sübhâne rabbiyel a\'lâ',
        'Sübhâne rabbiyel azîm',
        'Semiallahu limen hamideh',
        'Rabbena leke\'l-hamd',
      ],
      correctAnswer: 1,
      explanation: 'Rükûda "Sübhâne rabbiyel azîm" (3 kere) okunur.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Secdede hangi dua okunur?',
      options: [
        'Sübhâne rabbiyel azîm',
        'Sübhâne rabbiyel a\'lâ',
        'Semiallahu limen hamideh',
        'Ettehiyyâtü',
      ],
      correctAnswer: 1,
      explanation: 'Secdede "Sübhâne rabbiyel a\'lâ" (3 kere) okunur.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Rükûdan doğrulurken hangi dualar okunur?',
      options: [
        'Sadece Semiallahu limen hamideh',
        'Semiallahu limen hamideh ve Rabbena leke\'l-hamd',
        'Sadece Rabbena leke\'l-hamd',
        'Ettehiyyâtü',
      ],
      correctAnswer: 1,
      explanation: 'Rükûdan doğrulurken "Semiallahu limen hamideh" ve "Rabbena leke\'l-hamd" okunur.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'İki rekatlı namazda son oturuşta hangi dualar okunur?',
      options: [
        'Sadece Ettehiyyâtü',
        'Ettehiyyâtü, Allahümme salli, barik ve Rabbena',
        'Sadece Allahümme salli',
        'Sadece Rabbena',
      ],
      correctAnswer: 1,
      explanation: 'Son oturuşta Ettehiyyâtü, Allahümme salli, barik ve Rabbena duaları okunur.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Namazın sonunda ne yapılır?',
      options: [
        'Sadece sağa selam verilir',
        'Sadece sola selam verilir',
        'Önce sağa, sonra sola selam verilir',
        'Selam verilmez',
      ],
      correctAnswer: 2,
      explanation: 'Namazın sonunda önce sağa, sonra sola selam verilir.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Sabah namazı kaç rekattır?',
      options: [
        '2 rekat',
        '4 rekat',
        '2 sünnet + 2 farz',
        '4 sünnet + 4 farz',
      ],
      correctAnswer: 2,
      explanation: 'Sabah namazı 2 sünnet + 2 farz olmak üzere toplam 4 rekattır.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Öğle namazı kaç rekattır?',
      options: [
        '4 rekat',
        '4 sünnet + 4 farz + 2 sünnet',
        '2 sünnet + 2 farz',
        '3 farz + 2 sünnet',
      ],
      correctAnswer: 1,
      explanation: 'Öğle namazı 4 sünnet + 4 farz + 2 son sünnet olmak üzere toplam 10 rekattır.',
      category: 'namaz',
    ),
    QuizQuestion(
      question: 'Akşam namazı kaç rekattır?',
      options: [
        '2 sünnet + 2 farz',
        '3 farz + 2 sünnet',
        '4 sünnet + 4 farz',
        '4 farz + 2 sünnet',
      ],
      correctAnswer: 1,
      explanation: 'Akşam namazı 3 farz + 2 sünnet olmak üzere toplam 5 rekattır.',
      category: 'namaz',
    ),
  ];

  // Abdest soruları
  static final List<QuizQuestion> abdestQuestions = [
    QuizQuestion(
      question: 'Abdestin ilk adımı nedir?',
      options: [
        'Elleri yıkamak',
        'Niyet etmek',
        'Yüzü yıkamak',
        'Kolları yıkamak',
      ],
      correctAnswer: 1,
      explanation: 'Abdestin ilk adımı niyet etmektir.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Eller kaç kere yıkanır?',
      options: [
        'Bir kere',
        'İki kere',
        'Üç kere',
        'Dört kere',
      ],
      correctAnswer: 2,
      explanation: 'Eller bileklere kadar üç kere yıkanır.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Ağız ve burun kaç kere yıkanır?',
      options: [
        'Bir kere',
        'İki kere',
        'Üç kere',
        'Dört kere',
      ],
      correctAnswer: 2,
      explanation: 'Ağız ve burun üçer kez yıkanır.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Kollar nasıl yıkanır?',
      options: [
        'Sadece eller',
        'Dirseklerle birlikte üç defa',
        'Sadece dirsekler',
        'İki kere',
      ],
      correctAnswer: 1,
      explanation: 'Kollar dirseklerle birlikte üç defa yıkanır.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Baş nasıl mesh edilir?',
      options: [
        'Tamamı mesh edilir',
        'Dörtte biri mesh edilir',
        'Yarısı mesh edilir',
        'Mesh edilmez',
      ],
      correctAnswer: 1,
      explanation: 'Başın dörtte biri mesh edilir.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Kulaklar nasıl mesh edilir?',
      options: [
        'Sadece dışı',
        'İçi işaret parmaklarıyla, arkası başparmakla',
        'Sadece içi',
        'Mesh edilmez',
      ],
      correctAnswer: 1,
      explanation: 'Kulakların içi işaret parmaklarıyla, arkası başparmakla mesh edilir.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Ayaklar nasıl yıkanır?',
      options: [
        'Sadece ayaklar',
        'Topuklarla birlikte üç kez',
        'İki kere',
        'Bir kere',
      ],
      correctAnswer: 1,
      explanation: 'Ayaklar topuklarla birlikte üç kez yıkanır.',
      category: 'abdest',
    ),
    QuizQuestion(
      question: 'Abdest kaç adımdan oluşur?',
      options: [
        '6 adım',
        '7 adım',
        '8 adım',
        '9 adım',
      ],
      correctAnswer: 2,
      explanation: 'Abdest 8 adımdan oluşur: Niyet, Eller, Ağız-Burun-Yüz, Yüz, Kollar, Baş, Kulaklar, Ayaklar.',
      category: 'abdest',
    ),
  ];

  // Dua soruları
  static final List<QuizQuestion> duaQuestions = [
    QuizQuestion(
      question: '"Sübhâne rabbiyel azîm" duası nerede okunur?',
      options: [
        'Secdede',
        'Rükûda',
        'Kıyamda',
        'Oturuşta',
      ],
      correctAnswer: 1,
      explanation: '"Sübhâne rabbiyel azîm" duası rükûda okunur.',
      category: 'dua',
    ),
    QuizQuestion(
      question: '"Sübhâne rabbiyel a\'lâ" duası nerede okunur?',
      options: [
        'Rükûda',
        'Secdede',
        'Kıyamda',
        'Oturuşta',
      ],
      correctAnswer: 1,
      explanation: '"Sübhâne rabbiyel a\'lâ" duası secdede okunur.',
      category: 'dua',
    ),
    QuizQuestion(
      question: '"Semiallahu limen hamideh" duası nerede okunur?',
      options: [
        'Rükûda',
        'Rükûdan doğrulurken',
        'Secdede',
        'Kıyamda',
      ],
      correctAnswer: 1,
      explanation: '"Semiallahu limen hamideh" duası rükûdan doğrulurken okunur.',
      category: 'dua',
    ),
    QuizQuestion(
      question: 'Ettehiyyâtü duası nerede okunur?',
      options: [
        'Kıyamda',
        'Rükûda',
        'Secdede',
        'Oturuşta',
      ],
      correctAnswer: 3,
      explanation: 'Ettehiyyâtü duası oturuşta okunur.',
      category: 'dua',
    ),
    QuizQuestion(
      question: 'Namazın sonunda hangi dua okunur?',
      options: [
        'Sadece Ettehiyyâtü',
        'Ettehiyyâtü, Allahümme salli, barik ve Rabbena',
        'Sadece Rabbena',
        'Sadece Allahümme salli',
      ],
      correctAnswer: 1,
      explanation: 'Namazın sonunda Ettehiyyâtü, Allahümme salli, barik ve Rabbena duaları okunur.',
      category: 'dua',
    ),
  ];

  // Tüm soruları birleştir
  static List<QuizQuestion> getAllQuestions() {
    return [
      ...namazQuestions,
      ...abdestQuestions,
      ...duaQuestions,
    ];
  }

  // Kategoriye göre soruları al
  static List<QuizQuestion> getQuestionsByCategory(String category) {
    switch (category) {
      case 'namaz':
        return namazQuestions;
      case 'abdest':
        return abdestQuestions;
      case 'dua':
        return duaQuestions;
      default:
        return getAllQuestions();
    }
  }

  // Rastgele sorular al
  static List<QuizQuestion> getRandomQuestions({int count = 10, String? category}) {
    final questions = category != null
        ? getQuestionsByCategory(category)
        : getAllQuestions();
    
    questions.shuffle();
    return questions.take(count).toList();
  }
}


