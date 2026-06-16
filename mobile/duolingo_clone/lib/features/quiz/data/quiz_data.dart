import 'quiz_level_model.dart';

class QuizData {
  static List<QuizLevel> getLevels() {
    return getEnglishLevels();
  }

  static List<QuizLevel> getEnglishLevels() {
    return [
      // Level 1 - Basic Introduction
      QuizLevel(
        id: 1,
        title: 'Perkenalan',
        description: 'Belajar sapaan dan perkenalan dasar',
        totalQuestions: 5,
        category: 'Dasar',
        isLocked: false, // First level is unlocked
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Terjemahkan: "Halo"',
            options: ['Hello', 'Goodbye', 'Please', 'Sorry'],
            correctAnswerIndex: 0,
            explanation: '"Hello" artinya "Halo"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Selamat pagi"',
            options: ['Good night', 'Good afternoon', 'Good morning', 'Hello'],
            correctAnswerIndex: 2,
            explanation: '"Good morning" artinya "Selamat pagi"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Terima kasih"',
            options: ['Please', 'Thank you', 'You\'re welcome', 'Excuse me'],
            correctAnswerIndex: 1,
            explanation: '"Thank you" artinya "Terima kasih"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Tolong"',
            options: ['Thank you', 'Sorry', 'Please', 'Excuse me'],
            correctAnswerIndex: 2,
            explanation: '"Please" artinya "Tolong"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Selamat tinggal"',
            options: ['Hello', 'Goodbye', 'Good morning', 'See you'],
            correctAnswerIndex: 1,
            explanation: '"Goodbye" artinya "Selamat tinggal"',
            difficulty: 'easy',
          ),
        ],
      ),
      
      // Level 2 - Numbers
      QuizLevel(
        id: 2,
        title: 'Angka 1-10',
        description: 'Belajar berhitung dari 1 sampai 10',
        totalQuestions: 5,
        category: 'Angka',
        isLocked: false, // Unlocked after completing level 1
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Terjemahkan: "Satu"',
            options: ['Two', 'Three', 'One', 'Four'],
            correctAnswerIndex: 2,
            explanation: '"One" artinya "Satu"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Lima"',
            options: ['Four', 'Five', 'Six', 'Seven'],
            correctAnswerIndex: 1,
            explanation: '"Five" artinya "Lima"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Delapan"',
            options: ['Seven', 'Eight', 'Nine', 'Ten'],
            correctAnswerIndex: 1,
            explanation: '"Eight" artinya "Delapan"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Sepuluh"',
            options: ['Nine', 'Ten', 'Eleven', 'Twelve'],
            correctAnswerIndex: 1,
            explanation: '"Ten" artinya "Sepuluh"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Tiga"',
            options: ['Three', 'Two', 'Four', 'Five'],
            correctAnswerIndex: 0,
            explanation: '"Three" artinya "Tiga"',
            difficulty: 'easy',
          ),
        ],
      ),
      
      // Level 3 - Family Members
      QuizLevel(
        id: 3,
        title: 'Keluarga',
        description: 'Belajar nama anggota keluarga',
        totalQuestions: 5,
        category: 'Keluarga',
        isLocked: true, // Locked until level 2 is completed
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Terjemahkan: "Ibu"',
            options: ['Sister', 'Mother', 'Daughter', 'Aunt'],
            correctAnswerIndex: 1,
            explanation: '"Mother" artinya "Ibu"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Ayah"',
            options: ['Brother', 'Uncle', 'Father', 'Grandfather'],
            correctAnswerIndex: 2,
            explanation: '"Father" artinya "Ayah"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Kakak/Adik laki-laki"',
            options: ['Cousin', 'Brother', 'Uncle', 'Nephew'],
            correctAnswerIndex: 1,
            explanation: '"Brother" artinya "Kakak/Adik laki-laki"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Kakak/Adik perempuan"',
            options: ['Sister', 'Cousin', 'Aunt', 'Mother'],
            correctAnswerIndex: 0,
            explanation: '"Sister" artinya "Kakak/Adik perempuan"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Nenek"',
            options: ['Mother', 'Aunt', 'Grandmother', 'Daughter'],
            correctAnswerIndex: 2,
            explanation: '"Grandmother" artinya "Nenek"',
            difficulty: 'hard',
          ),
        ],
      ),
      
      // Level 4 - Food and Drinks
      QuizLevel(
        id: 4,
        title: 'Makanan & Minuman',
        description: 'Belajar nama makanan dan minuman umum',
        totalQuestions: 5,
        category: 'Makanan',
        isLocked: true,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Terjemahkan: "Air"',
            options: ['Milk', 'Juice', 'Water', 'Coffee'],
            correctAnswerIndex: 2,
            explanation: '"Water" artinya "Air"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Roti"',
            options: ['Rice', 'Bread', 'Meat', 'Fish'],
            correctAnswerIndex: 1,
            explanation: '"Bread" artinya "Roti"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Susu"',
            options: ['Cheese', 'Egg', 'Milk', 'Butter'],
            correctAnswerIndex: 2,
            explanation: '"Milk" artinya "Susu"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Kopi"',
            options: ['Tea', 'Coffee', 'Juice', 'Water'],
            correctAnswerIndex: 1,
            explanation: '"Coffee" artinya "Kopi"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Nasi"',
            options: ['Pasta', 'Bread', 'Rice', 'Pizza'],
            correctAnswerIndex: 2,
            explanation: '"Rice" artinya "Nasi"',
            difficulty: 'hard',
          ),
        ],
      ),
      
      // Level 5 - Colors
      QuizLevel(
        id: 5,
        title: 'Warna',
        description: 'Belajar warna dasar',
        totalQuestions: 5,
        category: 'Warna',
        isLocked: true,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Terjemahkan: "Merah"',
            options: ['Blue', 'Green', 'Red', 'Yellow'],
            correctAnswerIndex: 2,
            explanation: '"Red" artinya "Merah"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Biru"',
            options: ['Green', 'Blue', 'Black', 'White'],
            correctAnswerIndex: 1,
            explanation: '"Blue" artinya "Biru"',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Kuning"',
            options: ['Yellow', 'Orange', 'Pink', 'Purple'],
            correctAnswerIndex: 0,
            explanation: '"Yellow" artinya "Kuning"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Hijau"',
            options: ['Red', 'Blue', 'Green', 'Black'],
            correctAnswerIndex: 2,
            explanation: '"Green" artinya "Hijau"',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Terjemahkan: "Putih"',
            options: ['Black', 'White', 'Grey', 'Brown'],
            correctAnswerIndex: 1,
            explanation: '"White" artinya "Putih"',
            difficulty: 'hard',
          ),
        ],
      ),
    ];
  }

  static List<QuizLevel> getMathLevels() {
    return [
      QuizLevel(
        id: 101,
        title: 'Penjumlahan Dasar',
        description: 'Latihan menjumlahkan angka kecil',
        totalQuestions: 5,
        category: 'Matematika',
        isLocked: false,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Berapakah 2 + 3?',
            options: ['4', '5', '6', '7'],
            correctAnswerIndex: 1,
            explanation: '2 + 3 = 5.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 7 + 1?',
            options: ['6', '7', '8', '9'],
            correctAnswerIndex: 2,
            explanation: 'Jika 7 ditambah 1, hasilnya 8.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 4 + 6?',
            options: ['8', '9', '10', '12'],
            correctAnswerIndex: 2,
            explanation: '4 + 6 = 10.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 9 + 5?',
            options: ['13', '14', '15', '16'],
            correctAnswerIndex: 1,
            explanation: '9 + 5 = 14.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 12 + 8?',
            options: ['18', '19', '20', '21'],
            correctAnswerIndex: 2,
            explanation: '12 + 8 = 20.',
            difficulty: 'medium',
          ),
        ],
      ),
      QuizLevel(
        id: 102,
        title: 'Pengurangan Dasar',
        description: 'Latihan mengurangi angka dengan mudah',
        totalQuestions: 5,
        category: 'Matematika',
        isLocked: true,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Berapakah 5 - 2?',
            options: ['2', '3', '4', '5'],
            correctAnswerIndex: 1,
            explanation: '5 dikurangi 2 sama dengan 3.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 10 - 4?',
            options: ['5', '6', '7', '8'],
            correctAnswerIndex: 1,
            explanation: '10 - 4 = 6.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 15 - 7?',
            options: ['6', '7', '8', '9'],
            correctAnswerIndex: 2,
            explanation: '15 - 7 = 8.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 20 - 9?',
            options: ['9', '10', '11', '12'],
            correctAnswerIndex: 2,
            explanation: '20 - 9 = 11.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 30 - 16?',
            options: ['12', '13', '14', '15'],
            correctAnswerIndex: 2,
            explanation: '30 - 16 = 14.',
            difficulty: 'hard',
          ),
        ],
      ),
      QuizLevel(
        id: 103,
        title: 'Perkalian',
        description: 'Pahami perkalian sebagai penjumlahan berulang',
        totalQuestions: 5,
        category: 'Matematika',
        isLocked: true,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Berapakah 2 x 4?',
            options: ['6', '8', '10', '12'],
            correctAnswerIndex: 1,
            explanation: '2 x 4 sama dengan 4 + 4 = 8.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 3 x 5?',
            options: ['12', '15', '18', '20'],
            correctAnswerIndex: 1,
            explanation: '3 x 5 = 15.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 6 x 4?',
            options: ['20', '22', '24', '26'],
            correctAnswerIndex: 2,
            explanation: '6 x 4 = 24.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 7 x 8?',
            options: ['54', '56', '58', '64'],
            correctAnswerIndex: 1,
            explanation: '7 x 8 = 56.',
            difficulty: 'hard',
          ),
          QuizQuestion(
            question: 'Berapakah 9 x 6?',
            options: ['48', '52', '54', '60'],
            correctAnswerIndex: 2,
            explanation: '9 x 6 = 54.',
            difficulty: 'hard',
          ),
        ],
      ),
      QuizLevel(
        id: 104,
        title: 'Pembagian',
        description: 'Latihan membagi bilangan dengan hasil bulat',
        totalQuestions: 5,
        category: 'Matematika',
        isLocked: true,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Berapakah 8 : 2?',
            options: ['2', '3', '4', '5'],
            correctAnswerIndex: 2,
            explanation: '8 dibagi 2 sama dengan 4.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 12 : 3?',
            options: ['3', '4', '5', '6'],
            correctAnswerIndex: 1,
            explanation: '12 : 3 = 4.',
            difficulty: 'easy',
          ),
          QuizQuestion(
            question: 'Berapakah 25 : 5?',
            options: ['4', '5', '6', '7'],
            correctAnswerIndex: 1,
            explanation: '25 : 5 = 5.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 42 : 6?',
            options: ['6', '7', '8', '9'],
            correctAnswerIndex: 1,
            explanation: '42 : 6 = 7.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 72 : 9?',
            options: ['7', '8', '9', '10'],
            correctAnswerIndex: 1,
            explanation: '72 : 9 = 8.',
            difficulty: 'hard',
          ),
        ],
      ),
      QuizLevel(
        id: 105,
        title: 'Campuran',
        description: 'Gabungan operasi hitung sederhana',
        totalQuestions: 5,
        category: 'Matematika',
        isLocked: true,
        progress: 0.0,
        questions: [
          QuizQuestion(
            question: 'Berapakah 4 + 3 x 2?',
            options: ['10', '12', '14', '16'],
            correctAnswerIndex: 0,
            explanation: 'Kerjakan perkalian dulu: 3 x 2 = 6, lalu 4 + 6 = 10.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah (8 + 4) : 3?',
            options: ['3', '4', '5', '6'],
            correctAnswerIndex: 1,
            explanation: '8 + 4 = 12, lalu 12 : 3 = 4.',
            difficulty: 'medium',
          ),
          QuizQuestion(
            question: 'Berapakah 20 - 2 x 5?',
            options: ['8', '10', '12', '15'],
            correctAnswerIndex: 1,
            explanation: '2 x 5 = 10, lalu 20 - 10 = 10.',
            difficulty: 'hard',
          ),
          QuizQuestion(
            question: 'Berapakah 6 x 3 - 4?',
            options: ['12', '13', '14', '15'],
            correctAnswerIndex: 2,
            explanation: '6 x 3 = 18, lalu 18 - 4 = 14.',
            difficulty: 'hard',
          ),
          QuizQuestion(
            question: 'Berapakah 9 + 12 : 4?',
            options: ['10', '11', '12', '13'],
            correctAnswerIndex: 2,
            explanation: '12 : 4 = 3, lalu 9 + 3 = 12.',
            difficulty: 'hard',
          ),
        ],
      ),
    ];
  }
  
  static QuizProgress getProgress() {
    final levels = getLevels();
    final completedLevels = levels.where((level) => level.stars > 0).length;
    final totalStars = levels.fold(0, (sum, level) => sum + level.stars);
    final maxStars = levels.length * 3;
    final overallProgress = completedLevels / levels.length;
    
    return QuizProgress(
      currentLevel: completedLevels + 1,
      totalLevels: levels.length,
      totalStars: totalStars,
      maxStars: maxStars,
      overallProgress: overallProgress,
    );
  }
}
