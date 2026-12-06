import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://togptodcwjwxqyytuirz.supabase.co');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: 'sb_publishable_lVSd1sOSU0Lv0VF39YBL-g_aEndmGLd');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    runApp(const ConfigurationApp());
    return;
  }
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const MadrasahkuApp());
}

class ConfigurationApp extends StatelessWidget {
  const ConfigurationApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: MadrasahkuTheme.light,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.school_rounded, size: 56, color: Color(0xFF176B5B)),
                  SizedBox(height: 18),
                  Text('Madrasahku', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text('Konfigurasi Supabase belum diatur. Tambahkan SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY saat build aplikasi.',
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );
}

class MadrasahkuTheme {
  static const green = Color(0xFF176B5B);
  static const ink = Color(0xFF172B2A);
  static const canvas = Color(0xFFF5F7F6);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: green, surface: Colors.white),
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE1E9E5))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE1E9E5))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: green, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFE9EFEC))),
        ),
      );
}

class MadrasahkuApp extends StatelessWidget {
  const MadrasahkuApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Madrasahku',
        debugShowCheckedModeBanner: false,
        theme: MadrasahkuTheme.light,
        home: const AuthGate(),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session = Supabase.instance.client.auth.currentSession;
          return session == null ? const LoginPage() : const HomePage();
        },
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  bool isRegister = false;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() { busy = true; error = null; });
    try {
      final auth = Supabase.instance.client.auth;
      if (isRegister) {
        await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {'full_name': name.text.trim()},
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pendaftaran berhasil. Periksa email jika verifikasi diminta.')),
          );
        }
      } else {
        await auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
    } on AuthException catch (e) {
      setState(() => error = e.message);
    } catch (_) {
      setState(() => error = 'Terjadi kendala. Periksa koneksi internet lalu coba kembali.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 76,
                    width: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: MadrasahkuTheme.green.withValues(alpha: .10), borderRadius: BorderRadius.circular(24)),
                    child: const Icon(Icons.school_rounded, color: MadrasahkuTheme.green, size: 42),
                  ),
                  const SizedBox(height: 24),
                  const Text('Madrasahku', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: MadrasahkuTheme.ink)),
                  const SizedBox(height: 8),
                  Text(isRegister ? 'Mulai kelola lembaga pendidikan Anda.' : 'Satu tempat untuk mengelola pendidikan.', style: const TextStyle(color: Colors.black54, fontSize: 15)),
                  const SizedBox(height: 30),
                  if (isRegister) ...[
                    TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_outline))),
                    const SizedBox(height: 14),
                  ],
                  TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined))),
                  const SizedBox(height: 14),
                  TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi', prefixIcon: Icon(Icons.lock_outline))),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    style: FilledButton.styleFrom(backgroundColor: MadrasahkuTheme.green, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(isRegister ? 'Buat akun' : 'Masuk', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => setState(() { isRegister = !isRegister; error = null; }),
                    child: Text(isRegister ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar sekarang'),
                  ),
                  const SizedBox(height: 28),
                  const Text('Aman • Terintegrasi • Mudah digunakan', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? institution;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadInstitution();
  }

  Future<void> loadInstitution() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final member = await Supabase.instance.client
          .from('institution_members')
          .select('institution_id, role, institutions(id, name, institution_type)')
          .eq('user_id', user.id)
          .eq('is_active', true)
          .limit(1)
          .maybeSingle();
      if (member != null && member['institutions'] != null) {
        institution = Map<String, dynamic>.from(member['institutions'] as Map);
      } else {
        final owned = await Supabase.instance.client
            .from('institutions')
            .select('id, name, institution_type')
            .eq('created_by', user.id)
            .limit(1)
            .maybeSingle();
        if (owned != null) institution = Map<String, dynamic>.from(owned);
      }
    } catch (_) {
      // A newly registered user may not have created an institution yet.
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signOut() async => Supabase.instance.client.auth.signOut();

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final displayName = user?.userMetadata?['full_name']?.toString().trim();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Madrasahku', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(tooltip: 'Keluar', onPressed: signOut, icon: const Icon(Icons.logout_rounded))],
      ),
      body: RefreshIndicator(
        onRefresh: loadInstitution,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF176B5B), Color(0xFF258A70)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SELAMAT DATANG', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(displayName?.isNotEmpty == true ? displayName! : (user?.email ?? 'Pengguna'), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Kelola lembaga pendidikan dengan lebih mudah.', style: TextStyle(color: Colors.white, height: 1.4)),
              ]),
            ),
            const SizedBox(height: 20),
            const Text('Lembaga Anda', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MadrasahkuTheme.ink)),
            const SizedBox(height: 10),
            if (loading)
              const Card(child: Padding(padding: EdgeInsets.all(22), child: Center(child: CircularProgressIndicator())))
            else if (institution == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.account_balance_outlined, color: MadrasahkuTheme.green, size: 30),
                    const SizedBox(height: 12),
                    const Text('Belum ada lembaga terdaftar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 6),
                    const Text('Pendaftaran lembaga akan tersedia pada tahap berikutnya.'),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final created = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(builder: (_) => const CreateInstitutionPage()),
                        );
                        if (created == true) loadInstitution();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Daftarkan lembaga'),
                    ),
                  ]),
                ),
              )
            else
              Card(
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE4F1EC), child: Icon(Icons.account_balance, color: MadrasahkuTheme.green)),
                  title: Text(institution!['name']?.toString() ?? 'Lembaga'),
                  subtitle: Text(institution!['institution_type']?.toString() ?? 'Lembaga pendidikan'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            const SizedBox(height: 24),
            const Text('Modul utama', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MadrasahkuTheme.ink)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: const [
                ModuleTile(icon: Icons.people_alt_outlined, title: 'Data Induk', subtitle: 'Siswa & guru'),
                ModuleTile(icon: Icons.menu_book_outlined, title: 'Akademik', subtitle: 'Kelas & pelajaran'),
                ModuleTile(icon: Icons.fact_check_outlined, title: 'Presensi', subtitle: 'Kehadiran'),
                ModuleTile(icon: Icons.calendar_month_outlined, title: 'Tahun Ajaran', subtitle: 'Semester aktif'),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Tahap 1 • Fondasi aplikasi', style: TextStyle(color: Colors.black45, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}


class CreateInstitutionPage extends StatefulWidget {
  const CreateInstitutionPage({super.key});

  @override
  State<CreateInstitutionPage> createState() => _CreateInstitutionPageState();
}

class _CreateInstitutionPageState extends State<CreateInstitutionPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final npsn = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final village = TextEditingController();
  final district = TextEditingController();
  final regency = TextEditingController();
  final province = TextEditingController();
  String type = 'MTs';
  bool busy = false;
  String? error;

  static const types = ['SD', 'MI', 'SMP', 'MTs', 'SMA', 'MA', 'SMK', 'Perguruan Tinggi', 'Lainnya'];

  String get level {
    switch (type) {
      case 'SD':
      case 'MI':
        return 'SD_MI';
      case 'SMP':
      case 'MTs':
        return 'SMP_MTs';
      case 'SMA':
      case 'MA':
        return 'SMA_MA';
      case 'SMK':
        return 'SMK';
      case 'Perguruan Tinggi':
        return 'Perguruan_Tinggi';
      default:
        return 'Lainnya';
    }
  }

  @override
  void dispose() {
    for (final controller in [name, npsn, email, phone, address, village, district, regency, province]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() { busy = true; error = null; });
    try {
      final row = await Supabase.instance.client.from('institutions').insert({
        'name': name.text.trim(),
        'institution_type': type,
        'education_level': level,
        'npsn': npsn.text.trim().isEmpty ? null : npsn.text.trim(),
        'email': email.text.trim().isEmpty ? null : email.text.trim(),
        'phone': phone.text.trim().isEmpty ? null : phone.text.trim(),
        'address': address.text.trim().isEmpty ? null : address.text.trim(),
        'village': village.text.trim().isEmpty ? null : village.text.trim(),
        'district': district.text.trim().isEmpty ? null : district.text.trim(),
        'regency': regency.text.trim().isEmpty ? null : regency.text.trim(),
        'province': province.text.trim().isEmpty ? null : province.text.trim(),
        'created_by': user.id,
      }).select('id').single();

      await Supabase.instance.client.from('institution_members').insert({
        'institution_id': row['id'],
        'user_id': user.id,
        'role': 'owner',
        'is_active': true,
      });

      if (mounted) Navigator.of(context).pop(true);
    } on PostgrestException catch (e) {
      setState(() => error = e.code == '23505'
          ? 'NPSN sudah terdaftar. Periksa kembali nomor NPSN.'
          : 'Belum berhasil menyimpan: ${e.message}');
    } catch (_) {
      setState(() => error = 'Terjadi kendala saat menyimpan. Silakan coba kembali.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(TextEditingController controller, String label, {TextInputType? keyboard, bool required = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboard,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: label),
          validator: required ? (v) => (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null : null,
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Daftarkan Lembaga', style: TextStyle(fontWeight: FontWeight.bold))),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Identitas lembaga', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              field(name, 'Nama lembaga', required: true),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Jenis lembaga'),
                  items: types.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: busy ? null : (v) => setState(() => type = v ?? type),
                ),
              ),
              field(npsn, 'NPSN (opsional)', keyboard: TextInputType.number),
              field(email, 'Email lembaga', keyboard: TextInputType.emailAddress),
              field(phone, 'Nomor telepon', keyboard: TextInputType.phone),
              const SizedBox(height: 8),
              const Text('Alamat lembaga', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              field(address, 'Alamat lengkap'),
              field(village, 'Desa / Kelurahan'),
              field(district, 'Kecamatan'),
              field(regency, 'Kabupaten / Kota'),
              field(province, 'Provinsi'),
              if (error != null) Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
              FilledButton(
                onPressed: busy ? null : save,
                style: FilledButton.styleFrom(backgroundColor: MadrasahkuTheme.green, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: busy
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Simpan lembaga'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );
}

class ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const ModuleTile({super.key, required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: MadrasahkuTheme.green, size: 27),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ]),
        ),
      );
}
