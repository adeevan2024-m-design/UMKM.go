import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../umkm_theme.dart';
import 'app_config.dart';
import 'tenant_context.dart';
import 'umkm_repository.dart';

class BackendSetupScreen extends StatelessWidget {
  const BackendSetupScreen({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/branding/umkm_go_mark.png',
                    width: 84,
                    height: 84,
                    semanticLabel: 'Logo UMKM.go',
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Hubungkan layanan usaha',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Untuk melindungi data dan memakai akun sungguhan, aplikasi '
                    'tidak menyediakan akun demo. Hubungkan project Supabase '
                    'sebelum masuk.',
                    textAlign: TextAlign.center,
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 16),
                    _AuthMessage(text: error!, isError: true),
                  ],
                  const SizedBox(height: 20),
                  const _AuthCard(
                    icon: Icons.cloud_outlined,
                    title: 'Konfigurasi build',
                    body: 'Build aplikasi dengan SUPABASE_URL dan '
                        'SUPABASE_ANON_KEY. Di GitHub, simpan keduanya sebagai '
                        'repository secrets untuk workflow iOS. Jangan pernah '
                        'memasukkan service_role key ke aplikasi.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CloudAuthScreen extends StatefulWidget {
  const CloudAuthScreen({super.key, required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  State<CloudAuthScreen> createState() => _CloudAuthScreenState();
}

class _CloudAuthScreenState extends State<CloudAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _businessController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _register = false;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _error;
  String? _success;
  String _businessType = 'retail';
  String _taxStatus = 'non_pkp';

  SupabaseClient get _client => Supabase.instance.client;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _businessController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akun UMKM.go')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/branding/umkm_go_mark.png',
                    width: 64,
                    height: 64,
                    alignment: Alignment.centerLeft,
                    semanticLabel: 'Logo UMKM.go',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _register ? 'Buat akun usaha' : 'Masuk dengan aman',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _register
                        ? 'Daftarkan pemilik dan ruang kerja usaha Anda.'
                        : 'Masukkan email dan kata sandi akun terdaftar.',
                    style: const TextStyle(color: UmkmColors.muted),
                  ),
                  const SizedBox(height: 20),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Masuk')),
                      ButtonSegment(value: true, label: Text('Daftar usaha')),
                    ],
                    selected: {_register},
                    onSelectionChanged: _busy
                        ? null
                        : (selection) => setState(() {
                              _register = selection.first;
                              _error = null;
                              _success = null;
                            }),
                  ),
                  const SizedBox(height: 18),
                  if (_error != null) ...[
                    _AuthMessage(text: _error!, isError: true),
                    const SizedBox(height: 12),
                  ],
                  if (_success != null) ...[
                    _AuthMessage(text: _success!, isError: false),
                    const SizedBox(height: 12),
                  ],
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (_register) ...[
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            decoration: const InputDecoration(
                              labelText: 'Nama lengkap pemilik',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 2
                                    ? 'Masukkan nama lengkap.'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _businessController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nama usaha',
                              prefixIcon: Icon(Icons.store_outlined),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 2
                                    ? 'Masukkan nama usaha.'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _businessType,
                            decoration: const InputDecoration(
                              labelText: 'Jenis usaha',
                              prefixIcon: Icon(Icons.category_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'retail',
                                child: Text('Toko / ritel'),
                              ),
                              DropdownMenuItem(
                                value: 'food_beverage',
                                child: Text('Kuliner / minuman'),
                              ),
                              DropdownMenuItem(
                                value: 'service',
                                child: Text('Jasa / layanan'),
                              ),
                              DropdownMenuItem(
                                value: 'craft',
                                child: Text('Kerajinan / produksi'),
                              ),
                              DropdownMenuItem(
                                value: 'other',
                                child: Text('Lainnya'),
                              ),
                            ],
                            onChanged: _busy
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _businessType = value);
                                    }
                                  },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Nomor telepon (opsional)',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _taxStatus,
                            decoration: const InputDecoration(
                              labelText: 'Status pajak',
                              prefixIcon: Icon(Icons.receipt_long_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'non_pkp',
                                child: Text('Non-PKP'),
                              ),
                              DropdownMenuItem(
                                value: 'pkp',
                                child: Text('PKP • tarif PPN sesuai aturan'),
                              ),
                            ],
                            onChanged: _busy
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _taxStatus = value);
                                    }
                                  },
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: [
                            _register
                                ? AutofillHints.newUsername
                                : AutofillHints.username,
                          ],
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(email)
                                ? null
                                : 'Masukkan alamat email yang valid.';
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          autofillHints: [
                            _register
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          textInputAction: _register
                              ? TextInputAction.next
                              : TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: 'Kata sandi',
                            helperText:
                                _register ? 'Minimal 8 karakter.' : null,
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Tampilkan kata sandi'
                                  : 'Sembunyikan kata sandi',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (value) => value == null ||
                                  value.length < (_register ? 8 : 1)
                              ? _register
                                  ? 'Kata sandi minimal 8 karakter.'
                                  : 'Kata sandi harus diisi.'
                              : null,
                        ),
                        if (_register) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Ulangi kata sandi',
                              prefixIcon: Icon(Icons.lock_reset_outlined),
                            ),
                            validator: (value) =>
                                value != _passwordController.text
                                    ? 'Kata sandi belum sama.'
                                    : null,
                          ),
                        ],
                        if (!_register)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _busy ? null : _sendPasswordReset,
                              child: const Text('Lupa kata sandi?'),
                            ),
                          ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _submit,
                            icon: _busy
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(_register
                                    ? Icons.person_add_alt_1
                                    : Icons.login),
                            label: Text(
                              _busy
                                  ? 'Memproses...'
                                  : _register
                                      ? 'Daftar dan buat usaha'
                                      : 'Masuk',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _AuthCard(
                    icon: Icons.verified_user_outlined,
                    title: 'Akun dan data terlindungi',
                    body: 'Kata sandi diverifikasi oleh Supabase Auth. Data '
                        'setiap usaha dibatasi oleh kebijakan akses database.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
      _success = null;
    });

    try {
      final email = _emailController.text.trim().toLowerCase();
      if (_register) {
        final response = await _client.auth.signUp(
          email: email,
          password: _passwordController.text,
          emailRedirectTo: AppConfig.authRedirectUrl,
          data: {
            'full_name': _nameController.text.trim(),
            'business_name': _businessController.text.trim(),
            'business_type': _businessType,
            'business_phone': _phoneController.text.trim(),
            'tax_status': _taxStatus,
          },
        );
        if (response.session == null) {
          setState(() {
            _register = false;
            _passwordController.clear();
            _confirmPasswordController.clear();
            _success = 'Pendaftaran akun berhasil dimulai. Buka email untuk '
                'memverifikasi akun, lalu masuk dengan kata sandi Anda.';
          });
          return;
        }
        await UmkmRepository(_client).createBusiness(
          name: _businessController.text,
          businessType: _businessType,
          phone: _phoneController.text,
          taxStatus: _taxStatus,
        );
      } else {
        await _client.auth.signInWithPassword(
          email: email,
          password: _passwordController.text,
        );
      }

      if (mounted) {
        widget.onAuthenticated();
        Navigator.of(context).pop();
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on PostgrestException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error =
              'Tidak dapat menyelesaikan permintaan. Periksa koneksi dan '
                  'konfigurasi backend, lalu coba lagi (${error.runtimeType}).',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Isi email akun terlebih dahulu.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _success = null;
    });
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: AppConfig.authRedirectUrl,
      );
      if (mounted) {
        setState(
          () => _success =
              'Jika email tersebut terdaftar, tautan pemulihan telah dikirim.',
        );
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error =
              'Tidak dapat mengirim tautan pemulihan (${error.runtimeType}).',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({
    super.key,
    required this.onCompleted,
    required this.onCancel,
  });

  final VoidCallback onCompleted;
  final VoidCallback onCancel;

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Atur ulang kata sandi'),
        leading: IconButton(
          tooltip: 'Batalkan',
          onPressed: _busy ? null : widget.onCancel,
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Buat kata sandi baru',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Gunakan setidaknya 8 karakter dan jangan bagikan '
                      'kata sandi Anda.',
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      _AuthMessage(text: _error!, isError: true),
                    ],
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: const InputDecoration(
                        labelText: 'Kata sandi baru',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (value) => value == null || value.length < 8
                          ? 'Kata sandi minimal 8 karakter.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmation,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Ulangi kata sandi baru',
                        prefixIcon: Icon(Icons.lock_reset_outlined),
                      ),
                      validator: (value) => value != _password.text
                          ? 'Kata sandi belum sama.'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(
                        _busy ? 'Menyimpan...' : 'Simpan kata sandi baru',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: _password.text),
      );
      if (mounted) widget.onCompleted();
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error =
              'Kata sandi belum dapat diperbarui (${error.runtimeType}).',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class BusinessSetupScreen extends StatefulWidget {
  const BusinessSetupScreen({
    super.key,
    required this.user,
    required this.onBusinessCreated,
  });

  final User user;
  final VoidCallback onBusinessCreated;

  @override
  State<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends State<BusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _businessController;
  late final TextEditingController _phoneController;
  String _businessType = 'retail';
  String _taxStatus = 'non_pkp';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final metadata = widget.user.userMetadata ?? const <String, dynamic>{};
    _businessController = TextEditingController(
      text: metadata['business_name'] as String? ?? '',
    );
    _phoneController = TextEditingController(
      text: metadata['business_phone'] as String? ?? '',
    );
    _businessType = metadata['business_type'] as String? ?? 'retail';
    _taxStatus = metadata['tax_status'] as String? ?? 'non_pkp';
  }

  @override
  void dispose() {
    _businessController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lengkapi profil usaha'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _busy ? null : _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Satu langkah lagi',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Akun ${widget.user.email ?? ''} belum memiliki usaha. '
                      'Lengkapi data di bawah untuk membuat tenant dan cabang '
                      'pertama.',
                      style: const TextStyle(color: UmkmColors.muted),
                    ),
                    const SizedBox(height: 20),
                    if (_error != null) ...[
                      _AuthMessage(text: _error!, isError: true),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _businessController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama usaha',
                        prefixIcon: Icon(Icons.store_outlined),
                      ),
                      validator: (value) =>
                          value == null || value.trim().length < 2
                              ? 'Nama usaha minimal 2 karakter.'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _businessType,
                      decoration: const InputDecoration(
                        labelText: 'Jenis usaha',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'retail', child: Text('Toko / ritel')),
                        DropdownMenuItem(
                            value: 'food_beverage',
                            child: Text('Kuliner / minuman')),
                        DropdownMenuItem(
                            value: 'service', child: Text('Jasa / layanan')),
                        DropdownMenuItem(
                            value: 'craft',
                            child: Text('Kerajinan / produksi')),
                        DropdownMenuItem(
                            value: 'other', child: Text('Lainnya')),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _businessType = value);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor telepon (opsional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _taxStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status pajak',
                        prefixIcon: Icon(Icons.receipt_long_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'non_pkp', child: Text('Non-PKP')),
                        DropdownMenuItem(
                            value: 'pkp',
                            child: Text('PKP • tarif PPN sesuai aturan')),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _taxStatus = value);
                              }
                            },
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : _createBusiness,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.add_business_outlined),
                      label: Text(
                        _busy ? 'Membuat ruang kerja...' : 'Buat usaha',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createBusiness() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await UmkmRepository(Supabase.instance.client).createBusiness(
        name: _businessController.text,
        businessType: _businessType,
        phone: _phoneController.text,
        taxStatus: _taxStatus,
      );
      if (mounted) widget.onBusinessCreated();
    } on PostgrestException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = 'Usaha belum dapat dibuat (${error.runtimeType}).',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    }
  }
}

class BusinessPickerScreen extends StatelessWidget {
  const BusinessPickerScreen({
    super.key,
    required this.memberships,
    required this.onSelect,
    required this.onSignOut,
  });

  final List<TenantContext> memberships;
  final ValueChanged<TenantContext> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih ruang kerja'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: memberships.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final membership = memberships[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: UmkmColors.successContainer,
                child: Icon(Icons.store_outlined, color: UmkmColors.forest),
              ),
              title: Text(membership.businessName),
              subtitle: Text(_roleLabel(membership.role)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onSelect(membership),
            ),
          );
        },
      ),
    );
  }

  static String _roleLabel(String role) => switch (role) {
        'owner' => 'Pemilik',
        'cashier' => 'Kasir',
        'warehouse' => 'Staff Gudang',
        'purchasing' => 'Staff Pembelian',
        _ => 'Anggota',
      };
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: UmkmColors.forest),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: const TextStyle(
                      fontSize: 12,
                      color: UmkmColors.muted,
                      height: 1.4,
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
}

class _AuthMessage extends StatelessWidget {
  const _AuthMessage({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? UmkmColors.error : UmkmColors.success;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            isError ? UmkmColors.errorContainer : UmkmColors.successContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            size: 20,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}
