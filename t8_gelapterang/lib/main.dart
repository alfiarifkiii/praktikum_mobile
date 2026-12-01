import 'package:flutter/material.dart';
import 'package:t8_gelapterang/theme.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          darkTheme: ThemeData.dark(useMaterial3: true),
          themeMode: themeProvider.themeMode,
          debugShowCheckedModeBanner: false,
          title: 'Setting Tema & Pengguna',
          home: const HomePage(),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final savedName = themeProvider.userName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Tema'),
        centerTitle: true,
        leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Menampilkan nama yang tersimpan jika sudah ada
              Text(
                savedName.isEmpty ? 'Halo, Pengguna!' : 'Halo, $savedName!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Input & Tombol Simpan Nama
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Masukkan Nama Pengguna',
                  hintText: savedName.isEmpty ? '-----' : savedName,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_nameController.text.trim().isNotEmpty) {
                      themeProvider.saveUserName(_nameController.text);
                      _nameController.clear();
                      FocusScope.of(context).unfocus();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nama pengguna berhasil disimpan!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan Nama'),
                ),
              ),

              const SizedBox(height: 30),

              // Bagian Tema (dari kode awal)
              Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                size: 150,
                color: isDark ? Colors.grey : Colors.orange,
              ),
              Text(
                isDark ? 'Poek' : 'Caang',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.grey : Colors.orange,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: SwitchListTile(
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  title: Text(isDark ? 'Aktif' : 'Tidak Aktif'),
                  value: isDark,
                  onChanged: (value) {
                    themeProvider.toggleTheme(value);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
