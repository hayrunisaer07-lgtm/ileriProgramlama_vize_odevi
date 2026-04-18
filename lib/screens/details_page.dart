import 'package:flutter/material.dart'; 
import 'package:intl/intl.dart'; // Tarihi göstermek için
import 'package:provider/provider.dart'; // State package
import '../models/diary_model.dart'; // Modeller
import '../providers/diary_provider.dart'; // State yapısı ve metodlar

// Yazıları hemen güncellemek için stateful kullandım 
class DetailPage extends StatefulWidget { 
  final Diary diary; 
  final int index; // Düzenleme için index şart

  const DetailPage({super.key, required this.diary, required this.index});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  
  // Düzenleme penceresini açan fonksiyon
  void _showEditDialog(BuildContext context) {
    // Mevcut yazıları kutucukların içine hazır getirelim
    final titleController = TextEditingController(text: widget.diary.title);
    final contentController = TextEditingController(text: widget.diary.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Anıyı Düzenle"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Başlık")),
            TextField(controller: contentController, decoration: const InputDecoration(labelText: "İçerik"), maxLines: 5),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Vazgeç")),
          ElevatedButton(
            onPressed: () {
              // Provider ı çağırıp güncellemeyi yaptım
              Provider.of<DiaryProvider>(context, listen: false)
                  .updateDiary(widget.index, titleController.text, contentController.text);
              // Listen false çünkü bir kere uyguluyoruz işlemi devamlı dinlemesine gerek yok
              Navigator.pop(context); // Dialog pencelerisi kapat
              setState(() {}); // Sayfadaki yazıları hemen güncelle
            },
            child: const Text("Güncelle"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Verileri güncel halini göstermek için Provider dan çekiyoruz ve değişkene atıyoruz
    final currentDiary = Provider.of<DiaryProvider>(context).items[widget.index];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Anı Detayı"),
        actions: [
          // Sağ üst köşeye düzenleme butonu ekledik
          IconButton(
            icon: const Icon(Icons.edit_note),
            onPressed: () => _showEditDialog(context),
          ),
        ],
      ),
      // Bu sayfada bir tane yapımız olduğu için single kullanmak daha mantıklı geldi
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentDiary.title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent),
            ),
            // Değiştirmeden onceki bilgiler
            const SizedBox(height: 10),
            // Dikey boşluk
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 18, color: Colors.grey),
                const SizedBox(width: 5),
                Text(
                  DateFormat('dd MMMM yyyy - HH:mm').format(currentDiary.date),
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
            const Divider(height: 40, thickness: 1),
            // Yatay hat
            Text(
              currentDiary.content,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
            // Değiştirmeden onceki bilgiler
          ],
        ),
      ),
    );
  }
}