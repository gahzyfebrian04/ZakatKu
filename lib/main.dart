
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ZakatKuApp());
}

const Color green = Color(0xFF16845B);
const Color lightGreen = Color(0xFFE8F5EE);
const Color darkGreen = Color(0xFF174D38);

// FORMAT ANGKA OTOMATIS
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final formatted = formatThousands(digits);
    final cursor = newValue.text
        .substring(
          0,
          newValue.selection.end
              .clamp(0, newValue.text.length)
              .toInt(),
        )
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;

    int position = 0;
    int counted = 0;

    while (position < formatted.length && counted < cursor) {
      if (formatted[position] != '.') {
        counted++;
      }
      position++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: position),
    );
  }
}

String formatThousands(String value) {
  final result = StringBuffer();

  for (int i = 0; i < value.length; i++) {
    if (i > 0 && (value.length - i) % 3 == 0) {
      result.write('.');
    }
    result.write(value[i]);
  }

  return result.toString();
}

int parseAngka(String value) {
  return int.parse(value.replaceAll('.', ''));
}

// MODEL RIWAYAT

class ZakatHistory {
  final String jenis;
  final String hasil;
  final DateTime tanggal;

  ZakatHistory({
    required this.jenis,
    required this.hasil,
    required this.tanggal,
  });
}

// APLIKASI UTAMA

class ZakatKuApp extends StatelessWidget {
  const ZakatKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZakatKu',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF8FAF9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8FAF9),
          foregroundColor: darkGreen,
          elevation: 0,
        ),
      ),
      home: const MainPage(),
    );
  }
}

// HALAMAN UTAMA

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;
  final List<ZakatHistory> history = [];

  void tambahRiwayat(ZakatHistory data) {
    setState(() {
      history.insert(0, data);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: selectedIndex == 0
          ? HomePage(onSave: tambahRiwayat)
          : HistoryPage(history: history),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}

// HALAMAN HOME

class HomePage extends StatelessWidget {
  final Function(ZakatHistory) onSave;

  const HomePage({super.key, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.mosque, color: green),
            SizedBox(width: 10),
            Text(
              'ZakatKu',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.volunteer_activism,
                    color: Colors.white,
                    size: 45,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Tunaikan Zakat,\nSucikan Harta',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Hitung kewajiban zakatmu dengan mudah '
                    'melalui aplikasi ZakatKu.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: green,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChooseZakatPage(
                            onSave: onSave,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Mulai Menghitung',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Layanan Kami',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: serviceCard(
                    Icons.account_balance_wallet,
                    'Zakat\nPenghasilan',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: serviceCard(
                    Icons.monetization_on,
                    'Zakat\nEmas',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: serviceCard(
                    Icons.volunteer_activism,
                    'Fidyah',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: green, size: 30),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Zakat merupakan kewajiban umat Islam '
                      'yang bertujuan untuk membersihkan '
                      'harta dan membantu sesama.',
                      style: TextStyle(
                        color: darkGreen,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceCard(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE5EDE8)),
      ),
      child: Column(
        children: [
          Icon(icon, color: green, size: 30),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// PILIH JENIS PERHITUNGAN

class ChooseZakatPage extends StatelessWidget {
  final Function(ZakatHistory) onSave;

  const ChooseZakatPage({super.key, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final types = [
      {
        'title': 'Zakat Penghasilan',
        'description': 'Hitung zakat dari gaji atau penghasilan.',
        'icon': Icons.account_balance_wallet,
      },
      {
        'title': 'Zakat Emas',
        'description': 'Hitung zakat dari nilai kepemilikan emas.',
        'icon': Icons.monetization_on,
      },
      {
        'title': 'Fidyah',
        'description': 'Hitung fidyah berdasarkan jumlah hari.',
        'icon': Icons.volunteer_activism,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pilih Jenis Perhitungan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mau menghitung apa?',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih jenis perhitungan sesuai kebutuhanmu.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 25),
          ...types.map((type) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InputZakatPage(
                        jenis: type['title'] as String,
                        onSave: onSave,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE2EBE5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          type['icon'] as IconData,
                          color: green,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type['title'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              type['description'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: green,
                        size: 17,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// HALAMAN INPUT DAN PERHITUNGAN

class InputZakatPage extends StatefulWidget {
  final String jenis;
  final Function(ZakatHistory) onSave;

  const InputZakatPage({
    super.key,
    required this.jenis,
    required this.onSave,
  });

  @override
  State<InputZakatPage> createState() => _InputZakatPageState();
}

class _InputZakatPageState extends State<InputZakatPage> {
  final formKey = GlobalKey<FormState>();

  final jumlahController = TextEditingController();
  final nisabController = TextEditingController();
  final biayaController = TextEditingController();

  double? hasil;
  bool sudahDisimpan = false;

  bool get isFidyah => widget.jenis == 'Fidyah';

  @override
  void dispose() {
    jumlahController.dispose();
    nisabController.dispose();
    biayaController.dispose();
    super.dispose();
  }

  String? validasi(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kolom ini wajib diisi';
    }

    final number = int.tryParse(
      value.replaceAll('.', '').trim(),
    );

    if (number == null || number <= 0) {
      return 'Masukkan angka lebih dari 0';
    }

    return null;
  }

  void hitung() {
    if (!formKey.currentState!.validate()) {
      setState(() {
        hasil = null;
        sudahDisimpan = false;
      });
      return;
    }

    final jumlah = parseAngka(jumlahController.text);

    double total;

    if (isFidyah) {
      final biaya = parseAngka(biayaController.text);
      total = (jumlah * biaya).toDouble();
    } else {
      final nisab = parseAngka(nisabController.text);
      total = jumlah >= nisab ? jumlah * 0.025 : 0;
    }

    setState(() {
      hasil = total;
      sudahDisimpan = false;
    });
  }

  String rupiah(double value) {
    return 'Rp ${formatThousands(value.toStringAsFixed(0))}';
  }

  void simpanRiwayat() {
    if (hasil == null || sudahDisimpan) return;

    widget.onSave(
      ZakatHistory(
        jenis: widget.jenis,
        hasil: rupiah(hasil!),
        tanggal: DateTime.now(),
      ),
    );

    setState(() {
      sudahDisimpan = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Perhitungan berhasil disimpan ke riwayat!',
        ),
        backgroundColor: green,
      ),
    );
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool formatRibuan = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: formatRibuan
              ? [ThousandsSeparatorInputFormatter()]
              : [FilteringTextInputFormatter.digitsOnly],
          validator: validasi,
          onChanged: (_) {
            if (hasil != null) {
              setState(() {
                hasil = null;
                sudahDisimpan = false;
              });
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFE2EBE5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Input Perhitungan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.calculate,
                color: green,
                size: 45,
              ),
              const SizedBox(height: 15),
              Text(
                widget.jenis,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Masukkan data dengan benar untuk '
                'mendapatkan hasil perhitungan.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 25),
              inputField(
                label: isFidyah
                    ? 'Jumlah hari'
                    : 'Jumlah harta / penghasilan (Rp)',
                hint: isFidyah
                    ? 'Contoh: 5'
                    : 'Contoh: 10.000.000',
                controller: jumlahController,
                formatRibuan: !isFidyah,
              ),
              const SizedBox(height: 20),
              inputField(
                label: isFidyah
                    ? 'Biaya fidyah per hari (Rp)'
                    : 'Nilai nisab (Rp)',
                hint: isFidyah
                    ? 'Contoh: 25.000'
                    : 'Contoh: 6.000.000',
                controller: isFidyah
                    ? biayaController
                    : nisabController,
                formatRibuan: true,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: hitung,
                  child: const Text(
                    'Hitung Sekarang',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (hasil != null) ...[
                const SizedBox(height: 25),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hasil Perhitungan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        rupiah(hasil!),
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isFidyah
                            ? 'Total fidyah berdasarkan jumlah hari dan biaya per hari.'
                            : hasil! > 0
                                ? 'Estimasi zakat sebesar 2,5%.'
                                : 'Belum mencapai nilai nisab yang dimasukkan.',
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: sudahDisimpan
                              ? null
                              : simpanRiwayat,
                          icon: const Icon(Icons.save),
                          label: Text(
                            sudahDisimpan
                                ? 'Sudah Disimpan'
                                : 'Simpan ke Riwayat',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 25),
              const Text(
                'Catatan: Perhitungan ini merupakan estimasi '
                'sederhana. Nilai nisab dan biaya fidyah perlu '
                'disesuaikan dengan ketentuan lembaga zakat '
                'yang berlaku.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HALAMAN RIWAYAT

class HistoryPage extends StatelessWidget {
  final List<ZakatHistory> history;

  const HistoryPage({
    super.key,
    required this.history,
  });

  String tanggal(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Perhitungan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 75,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Belum Ada Riwayat',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Hasil perhitunganmu akan muncul di sini.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE5EDE8),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.receipt_long,
                          color: green,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.jenis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tanggal(item.tanggal),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              item.hasil,
                              style: const TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
