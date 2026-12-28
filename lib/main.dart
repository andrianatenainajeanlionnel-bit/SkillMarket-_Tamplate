import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const String supabaseUrl = 'https://fwgubrcseaenzfwtxyiu.supabase.co';
const String supabaseAnonKey = 'sb_publishable_FjPxUD1ZrE84kvRVbcY-Mg_Nlv7ehEa';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const SkillMarketApp());
}

final supabase = Supabase.instance.client;

class AppConfig {
  static String adminPin = '123456';
  static String localMethodName = 'Mobile Money';
  static String mvolaNumber = '034 00 000 00';
  static String mvolaName = 'PROPRIETAIRE';
  static String airtmTag = '@proprietaire';
  static String externalPaymentLink = '';
  static String localCurrencySymbol = 'Ar';
  static int exchangeRateMga = 5000;

  static Future<void> load() async {
    try {
      final data = await supabase.from('app_settings').select().eq('id', 1).maybeSingle();
      if (data != null) {
        adminPin = data['admin_pin'] ?? '123456';
        localMethodName = data['local_method_name'] ?? 'Mobile Money';
        mvolaNumber = data['mvola_number'] ?? '034 00 000 00';
        mvolaName = data['mvola_name'] ?? 'PROPRIETAIRE';
        airtmTag = data['airtm_tag'] ?? '@proprietaire';
        externalPaymentLink = data['external_payment_link'] ?? '';
        localCurrencySymbol = data['local_currency_symbol'] ?? 'Ar';
        exchangeRateMga = (data['exchange_rate_mga'] as num?)?.toInt() ?? 5000;
      }
    } catch (_) {}
  }
}

String formatLocal(double euros) {
  if (AppConfig.localCurrencySymbol.trim().isEmpty || AppConfig.exchangeRateMga <= 1) {
    return '${euros.toStringAsFixed(2)} €';
  }
  final int converted = (euros * AppConfig.exchangeRateMga).round();
  final str = converted.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(str[i]);
  }
  return '${buffer.toString()} ${AppConfig.localCurrencySymbol}';
}

class SkillMarketApp extends StatelessWidget {
  const SkillMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillMarket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00B14F)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentSession != null) {
          return const MainNavigationScreen();
        }
        return const AuthScreen();
      },
    );
  }
}
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  Future<void> _authenticate() async {
    setState(() => _isLoading = true);
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      if (_isLogin) {
        await supabase.auth.signInWithPassword(email: email, password: password);
      } else {
        await supabase.auth.signUp(email: email, password: password);
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur de connexion Internet.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Connexion SkillMarket' : 'Créer un compte')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: Color(0xFF00B14F),
              child: Text('S', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 16),
            Text(
              _isLogin ? 'Bienvenue sur SkillMarket' : 'Rejoins SkillMarket',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Adresse e-mail', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mot de passe (6 caractères min.)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _authenticate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B14F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_isLoading ? 'Chargement...' : (_isLogin ? 'Se connecter' : 'S’inscrire')),
            ),
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(_isLogin ? 'Pas encore de compte ? S’inscrire' : 'Déjà un compte ? Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    AppConfig.load().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: _currentIndex == 0 ? const HomeScreen() : const WalletScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Services'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'Portefeuille'),
        ],
      ),
    );
  }
}

class ServiceModel {
  final String title;
  final String category;
  final String description;
  final String sellerName;
  final String? sellerId;
  final double sellerNetPrice;

  ServiceModel({
    required this.title,
    required this.category,
    required this.description,
    required this.sellerName,
    this.sellerId,
    required this.sellerNetPrice,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      title: map['title'] ?? '',
      category: map['category'] ?? 'Autre',
      description: map['description'] ?? '',
      sellerName: map['seller_name'] ?? 'Freelance',
      sellerId: map['seller_id'],
      sellerNetPrice: (map['seller_net_price'] as num).toDouble(),
    );
  }

  double get commission {
    if (sellerNetPrice <= 15) return 2.0;
    if (sellerNetPrice <= 20) return 4.0;
    return double.parse((sellerNetPrice * 0.20).toStringAsFixed(2));
  }

  double get publicPrice => double.parse((sellerNetPrice + commission).toStringAsFixed(2));
}
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<ServiceModel>> _fetchServices() async {
    await AppConfig.load();
    final data = await supabase.from('services').select().order('created_at', ascending: false);
    return (data as List).map((item) => ServiceModel.fromMap(item)).toList();
  }

  void _promptAdminPin() {
    final pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Accès Propriétaire (Admin)'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Code PIN Admin (défaut: 123456)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (pinController.text.trim() == AppConfig.adminPin) {
                Navigator.pop(ctx);
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminSettingsScreen()));
                setState(() {});
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Code PIN incorrect.'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Ouvrir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SkillMarket', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.vpn_key), tooltip: 'Réglages Admin', onPressed: _promptAdminPin),
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => setState(() {})),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => supabase.auth.signOut()),
        ],
      ),
      body: FutureBuilder<List<ServiceModel>>(
        future: _fetchServices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final services = snapshot.data ?? [];
          if (services.isEmpty) {
            return const Center(
              child: Text('Aucun service publié sur SkillMarket.\nAppuie sur + pour créer le premier !', textAlign: TextAlign.center),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(service.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text('Catégorie : ${service.category}'),
                      Text('Vendeur : ${service.sellerName}'),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text(
                              '${service.publicPrice.toStringAsFixed(2)} € (${formatLocal(service.publicPrice)})',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: const Color(0xFF00B14F),
                          ),
                          const Text('Commander →', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ServiceDetailScreen(service: service)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const CreateServiceScreen()),
          );
          if (created == true) setState(() {});
        },
        icon: const Icon(Icons.add),
        label: const Text('Vendre'),
      ),
    );
  }
}

class CreateServiceScreen extends StatefulWidget {
  const CreateServiceScreen({super.key});

  @override
  State<CreateServiceScreen> createState() => _CreateServiceScreenState();
}

class _CreateServiceScreenState extends State<CreateServiceScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _sellerController = TextEditingController();
  final _priceController = TextEditingController();
  String _selectedCategory = 'Rédaction & Traduction';
  double _netPrice = 0.0;
  bool _saving = false;

  double _calculateCommission(double price) {
    if (price <= 0) return 0.0;
    if (price <= 15) return 2.0;
    if (price <= 20) return 4.0;
    return double.parse((price * 0.20).toStringAsFixed(2));
  }

  Future<void> _submit() async {
    if (_titleController.text.isEmpty || _netPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Remplis le titre et un prix valide.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final user = supabase.auth.currentUser;
      final userEmail = user?.email ?? '';
      await supabase.from('services').insert({
        'title': _titleController.text.trim(),
        'category': _selectedCategory,
        'description': _descController.text.isEmpty ? 'Service professionnel.' : _descController.text.trim(),
        'seller_name': _sellerController.text.isEmpty ? userEmail.split('@').first : _sellerController.text.trim(),
        'seller_email': userEmail,
        'seller_id': user?.id,
        'seller_net_price': _netPrice,
        'payment_link': 'Config',
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final commission = _calculateCommission(_netPrice);
    final total = _netPrice + commission;

    return Scaffold(
      appBar: AppBar(title: const Text('Créer une annonce')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Titre du service', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'Rédaction & Traduction', child: Text('Rédaction & Traduction')),
                DropdownMenuItem(value: 'Design & Graphisme', child: Text('Design & Graphisme')),
                DropdownMenuItem(value: 'Vidéo & Audio', child: Text('Vidéo & Audio')),
                DropdownMenuItem(value: 'Programmation & Tech', child: Text('Programmation & Tech')),
              ],
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sellerController,
              decoration: const InputDecoration(labelText: 'Nom affiché du vendeur', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description du service', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Prix souhaité par le freelance (€)', border: OutlineInputBorder()),
              onChanged: (val) => setState(() => _netPrice = double.tryParse(val.replaceAll(',', '.')) ?? 0.0),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: Column(                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ton gain net : ${_netPrice.toStringAsFixed(2)} € (${formatLocal(_netPrice)})'),
                  Text('Commission plateforme : + ${commission.toStringAsFixed(2)} €'),
                  const Divider(),
                  Text('Prix affiché au client : ${total.toStringAsFixed(2)} € (${formatLocal(total)})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B14F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_saving ? 'Publication...' : 'Publier sur SkillMarket', style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
class ServiceDetailScreen extends StatefulWidget {
  final ServiceModel service;
  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final _refController = TextEditingController();
  String _paymentMode = 'Local';
  bool _processing = false;

  void _showPaymentSheet() {
    final s = widget.service;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isLocal = _paymentMode == 'Local';
            final isAirtm = _paymentMode == 'Airtm';
            final targetDisplay = isLocal
                ? '${AppConfig.mvolaNumber} (${AppConfig.mvolaName})'
                : (isAirtm ? AppConfig.airtmTag : AppConfig.externalPaymentLink);
            final copyValue = isLocal
                ? AppConfig.mvolaNumber
                : (isAirtm ? AppConfig.airtmTag : AppConfig.externalPaymentLink);

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Finaliser le paiement', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Choisir le mode de paiement', border: OutlineInputBorder()),
                    items: [
                      DropdownMenuItem(value: 'Local', child: Text(AppConfig.localMethodName)),
                      const DropdownMenuItem(value: 'Airtm', child: Text('Airtm / PayPal / Wise (International)')),
                      if (AppConfig.externalPaymentLink.isNotEmpty)
                        const DropdownMenuItem(value: 'LienWeb', child: Text('Paiement par lien web (Carte / Mobile)')),
                    ],
                    onChanged: (val) => setSheetState(() => _paymentMode = val!),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade700),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLocal
                              ? '1. Envoie exactement ${formatLocal(s.publicPrice)} via ${AppConfig.localMethodName} au :'
                              : (isAirtm
                                  ? '1. Envoie ${s.publicPrice.toStringAsFixed(2)} € vers :'
                                  : '1. Ouvre le lien de paiement pour régler ${s.publicPrice.toStringAsFixed(2)} € :'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(targetDisplay,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF00B14F))),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 20),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: copyValue));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Coordonnée copiée !')),
                                );
                              },
                            ),
                          ],
                        ),
                        if (_paymentMode == 'LienWeb')
                          TextButton.icon(
                            onPressed: () async {
                              final uri = Uri.tryParse(AppConfig.externalPaymentLink);
                              if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
                            },
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Ouvrir la page de paiement'),
                          ),
                        const Text('2. Entre la référence de transaction reçue ci-dessous :'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _refController,
                    decoration: const InputDecoration(
                      labelText: 'Référence SMS / ID transaction',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _processing
                        ? null
                        : () async {
                            if (_refController.text.trim().length < 4) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Entre une référence de transaction valide.')),
                              );
                              return;
                            }
                            setSheetState(() => _processing = true);
                            try {
                              await supabase.rpc('process_order', params: {
                                'p_service_title': s.title,
                                'p_seller_id': s.sellerId,
                                'p_net_price': s.sellerNetPrice,
                                'p_commission': s.commission,
                                'p_total_paid': s.publicPrice,
                                'p_payment_method': _paymentMode,
                                'p_transaction_ref': _refController.text.trim(),
                              });
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Commande confirmée et portefeuille vendeur crédité !')),
                                );
                                Navigator.pop(context);
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
                              }
                            } finally {
                              if (ctx.mounted) setSheetState(() => _processing = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00B14F),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(_processing ? 'Validation...' : 'Confirmer mon paiement'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du service')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Proposé par ${s.sellerName} • ${s.category}', style: const TextStyle(color: Colors.grey)),
            const Divider(height: 24),
            const Text('Description :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(s.description, style: const TextStyle(fontSize: 15)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('Part freelance :'), Text('${s.sellerNetPrice.toStringAsFixed(2)} € (${formatLocal(s.sellerNetPrice)})')],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('Frais de service :'), Text('${s.commission.toStringAsFixed(2)} € (${formatLocal(s.commission)})')],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total à payer :', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        '${s.publicPrice.toStringAsFixed(2)} € (${formatLocal(s.publicPrice)})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF00B14F)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showPaymentSheet,
                icon: const Icon(Icons.payment),
                label: Text('Commander (${s.publicPrice.toStringAsFixed(2)} € / ${formatLocal(s.publicPrice)})'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B14F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _amountController = TextEditingController();
  final _accountController = TextEditingController();
  String _method = 'Mobile Money';
  double _balance = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    setState(() => _loading = true);
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid != null) {
        final data = await supabase.from('wallets').select('balance').eq('user_id', uid).maybeSingle();
        if (data != null && mounted) {
          setState(() => _balance = (data['balance'] as num).toDouble());
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _withdraw() async {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0.0;
    if (amount <= 0 || amount > _balance || _accountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vérifie le montant et ton compte de réception.')),
      );
      return;
    }

    try {
      await supabase.rpc('request_withdrawal', params: {
        'p_amount': amount,
        'p_method': _method,
        'p_account_details': _accountController.text.trim(),
      });
      _amountController.clear();
      _accountController.clear();
      await _loadBalance();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande de retrait envoyée !')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }
   @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Portefeuille', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadBalance)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00B14F),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text('Solde disponible', style: TextStyle(color: Colors.white70, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('${_balance.toStringAsFixed(2)} €',
                            style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
                        Text('Soit ${formatLocal(_balance)}', style: const TextStyle(color: Colors.white, fontSize: 18)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Demander un retrait', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Méthode de retrait', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'Mobile Money', child: Text('Mobile Money (MVola / Wave / Orange)')),
                      DropdownMenuItem(value: 'Airtm', child: Text('Airtm (@AirTag)')),
                      DropdownMenuItem(value: 'PayPal / Virement', child: Text('PayPal / Virement Bancaire')),
                    ],
                    onChanged: (val) => setState(() => _method = val!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _accountController,
                    decoration: const InputDecoration(
                      labelText: 'Numéro Mobile Money, @AirTag ou IBAN/PayPal',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Montant à retirer (€)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _withdraw,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00B14F),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Envoyer la demande de retrait', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
    );
  }
}

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _pinController = TextEditingController(text: AppConfig.adminPin);
  final _methodNameController = TextEditingController(text: AppConfig.localMethodName);
  final _mvolaNumController = TextEditingController(text: AppConfig.mvolaNumber);
  final _mvolaNameController = TextEditingController(text: AppConfig.mvolaName);
  final _airtmController = TextEditingController(text: AppConfig.airtmTag);
  final _linkController = TextEditingController(text: AppConfig.externalPaymentLink);
  final _symbolController = TextEditingController(text: AppConfig.localCurrencySymbol);
  final _rateController = TextEditingController(text: AppConfig.exchangeRateMga.toString());
  bool _saving = false;

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    try {
      await supabase.from('app_settings').update({
        'admin_pin': _pinController.text.trim(),
        'local_method_name': _methodNameController.text.trim(),
        'mvola_number': _mvolaNumController.text.trim(),
        'mvola_name': _mvolaNameController.text.trim(),
        'airtm_tag': _airtmController.text.trim(),
        'external_payment_link': _linkController.text.trim(),
        'local_currency_symbol': _symbolController.text.trim(),
        'exchange_rate_mga': int.tryParse(_rateController.text.trim()) ?? 1,
      }).eq('id', 1);
      await AppConfig.load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Paramètres internationaux enregistrés !')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages Encaissement (Admin)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Personnalise les encaissements et la devise pour ton pays :',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pinController,
              decoration: const InputDecoration(labelText: 'Code PIN Admin', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _methodNameController,
              decoration: const InputDecoration(
                labelText: 'Nom du moyen local (ex: MVola, Wave, Virement IBAN)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _mvolaNumController,
              decoration: const InputDecoration(labelText: 'Numéro / IBAN d’encaissement', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _mvolaNameController,
              decoration: const InputDecoration(labelText: 'Nom du titulaire du compte', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _airtmController,
              decoration: const InputDecoration(labelText: 'Identifiant Airtm / PayPal / Wise', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _linkController,
              decoration: const InputDecoration(
                labelText: 'Lien de paiement web (Stripe / PayPal / Vanilla Pay)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbole devise locale (ex: Ar, FCFA, USD)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Taux de change pour 1 € (mettre 1 si uniquement en €)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _saveSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B14F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_saving ? 'Enregistrement...' : 'Sauvegarder la configuration', style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

                
