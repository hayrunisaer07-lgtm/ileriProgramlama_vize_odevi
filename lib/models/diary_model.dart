import 'package:hive/hive.dart'; // Local db nin kendisi

// Diary Modelleri 
/// Bu sınıf, uygulamadaki bir adet günlük notunun iskeletidir.
/// İçinde ne olacağını biz belirliyoruz.
class Diary {
  String title;    // Günlüğün başlığı 
  String content;  // Günlüğün içeriği
  DateTime date;   // Yazıldığı tarih ve saat

  // Bildiğimiz basit sınıf tanımlanması kodu
  Diary({
    required this.title,
    required this.content,
    required this.date,
  });
}

/// Hive normelde dialy vb şeyi tanımaz. Hive normalde binary (0,1) lerle çalışır
/// Bu sınıf Hive ' a datayı nasıl okuyacağına dair komutlar verer
class DiaryAdapter extends TypeAdapter<Diary> {
  
  
  
  @override
  final int typeId = 0;   // Hive içindeki benzersiz kimlik numaramız. 
  // Başka modeller eklersek, id 1 olacak (Tam liste indeksi mantığında çalışır)

  // Hive dosyadan veriyi getirince, onu tekrar "Diary" objesine dönüştürür.
  @override
  Diary read(BinaryReader reader) {
    return Diary(
      title: reader.readString(), // Önce başlığı oku
      content: reader.readString(), // Sonra içeriği oku
      // Tarihi milisaniye olarak kaydetmiştik, okurken tekrar tarihe çeviriyoruz
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  // Biz bir günlüğü kaydettiğimizde, onu Hive'ın anlayacağı dile parçalar.
  @override
  void write(BinaryWriter writer, Diary obj) {
    writer.writeString(obj.title);   // Başlığı yazı olarak yaz
    writer.writeString(obj.content); // İçeriği yazı olarak yaz
    // Tarihi, bilgisayarın daha kolay saklayabileceği bir tam sayıya int olarak çevirip yazıyoruz
    writer.writeInt(obj.date.millisecondsSinceEpoch);
  }
}