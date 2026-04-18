import 'package:flutter/material.dart';
import 'list_page.dart'; 

// Burada text editing controller kullandığım için widgeti staful yaptım
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Yazılanları takip eden kontrölcüü
  final TextEditingController _passwordController = TextEditingController();
  
  // Şimdilik sabit bir şifre belirleyelim 
  final String correctPassword = "1234";

  void _checkPassword() {
    if (_passwordController.text == correctPassword) {
      // Şifre doğruysa anıların yer aldığı sayfaya gideriz
      // pushReplacement kullanıyoruz ki geri dönüldüğünde login sayfasına atmasın
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ListPage()),
      );
    } else {
      // Şifre yanlışsa alt taraftan bir uyarı çıkarr
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Hatalı Şifre! Lütfen tekrar dene."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Havalı bir ikon 
            const Icon(Icons.lock_outline, size: 100, color: Colors.deepPurpleAccent),
            const SizedBox(height: 20),
            const Text(
              "Secret Diary",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            
            // Şifre Giriş Alanı
            TextField(
              controller: _passwordController,
              obscureText: true, // Şifreyi yıldızlı gösterir 
              keyboardType: TextInputType.number, // Sadece numara klavyesi açar
              decoration: InputDecoration(
                labelText: "Giriş Şifresi",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.key),
              ),
            ),
            const SizedBox(height: 25),
            
            // Giriş Butonu
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _checkPassword, // Şifre kontrolünü yapar
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Giriş Yap", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}