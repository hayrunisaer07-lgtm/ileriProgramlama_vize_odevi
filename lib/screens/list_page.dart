import 'package:diary_note/screens/details_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // State kütüphanesi
import '../providers/diary_provider.dart'; // State kodları
import 'package:intl/intl.dart'; // Tarih formatı için

// Flutterin kendi stateni (initstate) kullandığım için Widgeti stateful yaptım
class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  // Sayfa ilk açıldığında verileri Hive dan çekelim (initial state)
  @override
  void initState() {
    super.initState();
    // Niye microtask, flutter agaçı full çizdikten sonra direk istek gönderilir
    // Önceden gönderirse hata alma olasılığı yüksek
    Future.microtask(
      () => Provider.of<DiaryProvider>(context, listen: false).loadDiaries(),
    );
  }

  // Yeni günlük eklemek için çalışacak fonksiyon
  void _showAddDialog(BuildContext context) {
    final titleController =
        TextEditingController(); // Başlık kısmına ne yazdığımızı anında takip eder
    final contentController = TextEditingController(); // Buda içerik için

    showDialog(
      context: context, // Hangi widgette olduğumuzu flutter bilsin diye
      builder: (context) => AlertDialog(
        // Günlük ekleme için açılacak pencere
        title: const Text("Yeni Günlük Yaz"), // Başlık
        content: Column(
          // Pencerenin içi, sütün olarak
          mainAxisSize: MainAxisSize.min, // Ölçüsünü minimum yaptık
          children: [
            // Içinde yer alanlar
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: "Başlık"),
            ),
            // Başlık için input (controller kısmınada 26-27 satırdaki kodları ekledik)
            TextField(
              controller: contentController,
              decoration: const InputDecoration(hintText: "İçerik"),
              maxLines: 3,
            ),
            // İçerik için input maxLines - Yazıp doldurduğumuz ilk 3 satırdan sonra (eğer 4 geçersek) metinler yukarıya kaymaya doğru başlayacaktır
          ],
        ),
        // Eylem kısmı, eklemek ve iptal için
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          // Iptal yaptığımızda açılan pencereden çıkıyoruz
          ElevatedButton(
            // Kaydete tıkladığımızda işlem başlıyor
            onPressed: () {
              // Tikladık
              if (titleController.text.isNotEmpty) {
                // Başlığın boş olup olmamasını kontrol eder
                // Eğer isNotEmpty true dönerse o zaman işlemi yapıyoruz
                // false olursa (yani boş) ekranda takılı kalır ve bir şey yapmaz
                Provider.of<DiaryProvider>(
                  context,
                  listen: false,
                ).addDiary(titleController.text, contentController.text);
                Navigator.pop(context);
                // сontext yine nerde olduğumuzu fluttere tanımlar
                // addDiary - diary_providerde bulunan fonksiyonumuz
                // title ve content inputundaki değerleri gönderiyoruz
                // navigator.pop - kaydete tıkladığımızdan sonra bizim dialog penceremiz kapanır
              }
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Günlüklerim'),
        centerTitle: true, // yukarıdaki başlığı ortalar
      ),
      // Provider ı dinliyoruz veri değiştikçe burası otomatik yenilenir
      body: Container(
        width: double.infinity,
         // Burada biz image bulunan container e tum alanı kaplamasını söylüyoruz 
        height: double.infinity,
        // Uzukluk olarak da aynı şeyi diyoruz
        decoration: BoxDecoration(
          image: DecorationImage(
            fit: BoxFit.cover,
            // Tüm ekranımızı kaplamanı söylüyoruz
            image: AssetImage('lib/assets/background.jpg'),
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.8),
              // Eski versiyonlarda kullanılıyor, ama çalışıyor yinede
              // Şeffaflığı ayarlıyor 
              
              BlendMode.darken,
              // Renk tonu olarak koyu yapıyoruz
            ),
          ),
        ),
        child: Consumer<DiaryProvider>(
          builder: (context, provider, child) {
            if (provider.items.isEmpty) {
              return const Center(
                child: Text("Henüz hiç anı biriktirmemişsin..."),
              );
              // Yinede diary_providerle bizzat bağlantılıdır
              // orada yer alan listemizi kontrol eder
              // eğer boşsa bize sadece boş olduğuna dair metin verir
            }

            return ListView.builder(
              // Değilse liste için bir widget geri döndürürr
              itemCount: provider.items.length,
              // item listinin içinde kaç tane eleman varsa bir o kadar Card oluşturur
              itemBuilder: (context, index) {
                final diary = provider.items[index];
                // Listenin içinde geziniyoruz Card ın içinde göstermek için ve metinleri dizmek için kullanacağız
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  // Cardın kendisine içten boşluklar veriyoruz (yatay ve dikey)
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  // cardın cizimini yanları yumşak dörtken yapyoruz
                  child: ListTile(
                    // Metinleri gösterecek bir widget
                    title: Text(
                      diary.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    // başlık ve stilleri
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy - HH:mm').format(diary.date),
                    ),
                    // dateni formatla okunaklı bir tipe çevirip yerleştiriyoruz
                    trailing: IconButton(
                      // delete butonu
                      icon: const Icon(
                        Icons.delete_sweep,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => provider.deleteDiary(index),
                      // tıkladığımızda providerdeki fonksiyona indeksini gönderir ve dbdan siler
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailPage(
                            diary: diary,
                            index: index, // Artık index'i de gönderiyoruz
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      // Bizim ekleme butonumuz, tıkladığımızda 25. satırdaki kod çalışır
      // ve bizim ekleme yapmamız için dialog pencelerini açar
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }
}
