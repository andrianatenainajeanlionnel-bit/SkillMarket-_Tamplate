import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const FreelanceApp());
}

class FreelanceApp extends StatelessWidget {
  const FreelanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mon App Freelance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00B14F)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class ServiceModel {
  final String title;
  final String category;
  final String description;
  final String sellerName;
  final double sellerNetPrice;
  final String paymentLink;

  ServiceModel({
    required this.title,
    required this.category,
    required this.description,
    required this.sellerName,
    required this.sellerNetPrice,
    required this.paymentLink,
  });

  double get commission {
    if (sellerNetPrice <= 15) {
      return 2.0;
    } else if (sellerNetPrice <= 20) {
      return 4.0;
    } else {
      return double.parse((sellerNetPrice * 0.20).toStringAsFixed(2));
    }
  }

  double get publicPrice {
    return double.parse((sellerNetPrice + commission).toStringAsFixed(2));
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ServiceModel> _services = [
    ServiceModel(
      title: 'Traduction professionnelle Français - Anglais',
      category: 'Rédaction & Traduction',
      description: 'Je traduis vos documents jusqu’à 1000 mots avec relecture complète.',
      sellerName: 'Lionnel M.',
      sellerNetPrice: 15.0,
      paymentLink: 'https://paypal.me',
    ),
    ServiceModel(
      title: 'Création de logo moderne sur mesure',
      category: 'Design & Graphisme',
      description: 'Livraison en haute définition (PNG, JPG) avec 2 retouches incluses.',
      sellerName: 'Sarah K.',
      sellerNetPrice: 20.0,
      paymentLink: 'https://paypal.me',
    ),
    ServiceModel(
      title: 'Montage vidéo dynamique pour réseaux sociaux',
      category: 'Vidéo & Audio',
      description: 'Montage complet avec sous-titres et effets sonores (jusqu’à 3 min).',
      sellerName: 'Marc D.',
      sellerNetPrice: 30.0,
      paymentLink: 'https://paypal.me',
    ),
  ];

  void _addService(ServiceModel newService) {
    setState(() {
      _services.insert(0, newService);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Microservices', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _services.length,
        itemBuilder: (context, index) {
          final service = _services[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(
                service.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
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
                          '${service.publicPrice.toStringAsFixed(2)} €',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: const Color(0xFF00B14F),
                      ),
                      const Text('Voir détails →', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailScreen(service: service),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<ServiceModel>(
            context,
            MaterialPageRoute(builder: (_) => const CreateServiceScreen()),
          );
          if (result != null) {
            _addService(result);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Vendre un service'),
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
  final _paymentLinkController = TextEditingController(text: 'https://paypal.me');
  String _selectedCategory = 'Rédaction & Traduction';

  double _netPrice = 0.0;

  double _calculateCommission(double price) {
    if (price <= 0) return 0.0;
    if (price <= 15) return 2.0;
    if (price <= 20) return 4.0;
    return double.parse((price * 0.20).toStringAsFixed(2));
  }

  void _submit() {
    if (_titleController.text.isEmpty || _netPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Remplis au moins le titre et un prix valide.')),
      );
      return;
    }

    final service = ServiceModel(
      title: _titleController.text,
      category: _selectedCategory,
      description: _descController.text.isEmpty ? 'Service professionnel.' : _descController.text,
      sellerName: _sellerController.text.isEmpty ? 'Freelance' : _sellerController.text,
      sellerNetPrice: _netPrice,
      paymentLink: _paymentLinkController.text.trim(),
    );

    Navigator.pop(context, service);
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
              decoration: const InputDecoration(
                labelText: 'Titre du service',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                border: OutlineInputBorder(),
              ),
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
              decoration: const InputDecoration(
                labelText: 'Nom du vendeur',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description du service',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix souhaité par le freelance (€)',
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  _netPrice = double.tryParse(val.replaceAll(',', '.')) ?? 0.0;
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _paymentLinkController,
              decoration: const InputDecoration(
                labelText: 'Lien de paiement (Stripe, PayPal, etc.)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Revenu net freelance : ${_netPrice.toStringAsFixed(2)} €'),
                  Text('Commission plateforme : + ${commission.toStringAsFixed(2)} €'),
                  const Divider(),
                  Text(
                    'Prix affiché au client : ${total.toStringAsFixed(2)} €',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B14F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Publier l’annonce', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceDetailScreen extends StatelessWidget {
  final ServiceModel service;

  const ServiceDetailScreen({super.key, required this.service});

  Future<void> _openPayment(BuildContext context) async {
    final uri = Uri.tryParse(service.paymentLink);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lien de paiement invalide ou non configuré.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du service')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Proposé par ${service.sellerName} • ${service.category}',
                style: const TextStyle(color: Colors.grey)),
            const Divider(height: 24),
            const Text('Description :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(service.description, style: const TextStyle(fontSize: 15)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Part freelance :'),
                      Text('${service.sellerNetPrice.toStringAsFixed(2)} €'),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Frais de service (Commission) :'),
                      Text('${service.commission.toStringAsFixed(2)} €'),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total à payer :', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        '${service.publicPrice.toStringAsFixed(2)} €',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF00B14F)),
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
                onPressed: () => _openPayment(context),
                icon: const Icon(Icons.payment),
                label: Text('Commander (${service.publicPrice.toStringAsFixed(2)} €)'),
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
