import 'package:flutter/material.dart'; // Ekranlarla iletişim kurmak için
import 'package:hive/hive.dart'; // Local db
import '../models/diary_model.dart'; // Modellerimiz

/// Bu sınıf, ekranlarla veritabanı Hive arasındaki köprüdür (Bildiğimiz state management araçı)
class DiaryProvider with ChangeNotifier {
  // Verilerin saklanacağı kutunun adı
  final String _boxName = "diaryBox"; // niye _? Bu class dışında yanlışlıkla kullanılmaması amacıyla
  
  // Uygulama çalışırken günlükleri bu listede tutacağız
  List<Diary> _items = [];

  // Dışarıdan sadece listeyi okumaya izin veriyoruz, direkt değiştiremezler
  List<Diary> get items => _items;

  /// Uygulama açıldığında kutuyu açar ve içindeki notları listeye doldurur.
  /// Asenkron yapmamızın sebepilocal storage olsa bile sorgu gönderiyoruz sonuçta. 
  Future<void> loadDiaries() async {
    // void bu fonksiyon bize hiçbirşey geri döndürmez anlamına geliyor
    var box = await Hive.openBox<Diary>(_boxName);
    _items = box.values.toList();
    
    // Burada biz state manageleri verilerin geldiğine dair uyarı veriyoruz
    notifyListeners();
  }

  /// Yeni günlek ekleme fonksiyonu
  Future<void> addDiary(String title, String content) async {
    var box = await Hive.openBox<Diary>(_boxName);
    // title ve contenti referans aliyor tipleriyle birlikte db ya göndermek için
    final newDiary = Diary(
      title: title,
      content: content,
      date: DateTime.now(), // O anki tarih
    );

    await box.add(newDiary); // Veritabanına kaydet
    _items.add(newDiary);    // Listemize ekle (11 . satırdaki toplam veri listemizdeki değişkene)
    
    notifyListeners(); // Ekranlara haber ver, yani durumu (state) güncelliyoruz
  }

  /// Son olarak silme işlemi 
  Future<void> deleteDiary(int index) async {
    // Referans olarak listede yer alan indeksi alıyoruz db den silmek için 
    var box = await Hive.openBox<Diary>(_boxName);
    
    await box.deleteAt(index); 
    _items.removeAt(index);   
    
    notifyListeners(); 

    // Diğer fonksiyonlarda olduğu gibi aynı mantık
    // DB yi açıyoruz, datayı siliyoruz, state manager e durumun değiştiğine dair bilgi veriyoruz
  }
  /// Günlük güncellemesini yapmak için yazdığımız fonksiyon
  /// günlüğün, indeksini, yeni başlık ve , yeni içeriği referans alıyor 
  Future<void> updateDiary(int index, String title, String content) async {
    var box = await Hive.openBox<Diary>(_boxName);


    // Yeni aldığımız değerlerle model üzerinden bir dart objesi oluşturuyoruz
    final updatedDiary = Diary(
      title: title,
      content: content,
      date: DateTime.now(), // Güncelleme yapıldığı anın tarihini alıyoruz
    );

    // Hive da o index teki veriyi yenisiyle değiştiriyoruz
    await box.putAt(index, updatedDiary);
    
    // Kendi listemizde de güncelliyoruz
    _items[index] = updatedDiary;
    
    // Durumu ekranlara ilertiyoruz 
    notifyListeners();
  }
}