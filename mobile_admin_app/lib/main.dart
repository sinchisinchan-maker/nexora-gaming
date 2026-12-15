import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin_helpers.dart';

const String _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://kisfbwallzfyenqpzhjy.supabase.co',
);
const String _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue:
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imtpc2Zid2FsbHpmeWVucXB6aGp5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTcyOTI4ODUsImV4cCI6MjExMjg2ODg4NX0.Vo02pViSHW8FMntnrIS1DVDegbtkgCVINU9-m9rI5To',
);

class AdminColors {
  static const bg = Color(0xFF080A0D);
  static const surface = Color(0xFF11151B);
  static const card = Color(0xFF171D25);
  static const lime = Color(0xFFB6FF3B);
  static const purple = Color(0xFF9146FF);
  static const border = Color(0xFF292F39);
  static const muted = Color(0xFFA0A8B4);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);
  runApp(const ProviderScope(child: NexoraAdminApp()));
}

class NexoraAdminApp extends StatelessWidget {
  const NexoraAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'NEXORA ADMIN',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: AdminColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AdminColors.lime,
          onPrimary: AdminColors.bg,
          secondary: AdminColors.purple,
          surface: AdminColors.surface,
        ),
        textTheme: GoogleFonts.interTextTheme(base.textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: AdminColors.bg,
          elevation: 0,
        ),
      ),
      home: const AdminGateScreen(),
    );
  }
}

class AdminGateScreen extends StatefulWidget {
  const AdminGateScreen({super.key});

  @override
  State<AdminGateScreen> createState() => _AdminGateScreenState();
}

class _AdminGateScreenState extends State<AdminGateScreen> {
  final _client = Supabase.instance.client;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _checking = true;
  bool _signingIn = false;
  String? _role;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkRole() async {
    setState(() => _checking = true);
    final user = _client.auth.currentUser;
    if (user == null) {
      setState(() {
        _role = null;
        _checking = false;
      });
      return;
    }

    try {
      final profile = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _role = profile?['role'] as String?;
        _checking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _checking = false;
      });
    }
  }

  Future<void> _login() async {
    setState(() {
      _signingIn = true;
      _error = null;
    });
    try {
      await _client.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      await _checkRole();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_client.auth.currentUser != null && AdminHelpers.isPrivilegedRole(_role)) {
      return AdminConsoleHome(
        onSignedOut: () async {
          await _client.auth.signOut();
          await _checkRole();
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AdminColors.lime,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bolt_rounded, color: AdminColors.bg),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'NEXORA ADMIN',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Role-verified operations console (admin / moderator)',
                    style: TextStyle(color: AdminColors.muted, fontSize: 13),
                  ),
                  if (_client.auth.currentUser != null && !AdminHelpers.isPrivilegedRole(_role)) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AdminColors.error.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdminColors.error),
                      ),
                      child: Text(
                        'Signed-in role is "${_role ?? 'customer'}". Admin role required in public.profiles.',
                        style: const TextStyle(color: Colors.white, fontSize: 12.5),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Admin Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: AdminColors.error, fontSize: 12)),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.lime,
                        foregroundColor: AdminColors.bg,
                      ),
                      onPressed: _signingIn ? null : _login,
                      child: Text(_signingIn ? 'Signing in...' : 'SIGN IN AS ADMIN'),
                    ),
                  ),
                  if (_client.auth.currentUser != null) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () async {
                        await _client.auth.signOut();
                        await _checkRole();
                      },
                      child: const Text('Sign out current account'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminConsoleHome extends StatefulWidget {
  final VoidCallback onSignedOut;
  const AdminConsoleHome({super.key, required this.onSignedOut});

  @override
  State<AdminConsoleHome> createState() => _AdminConsoleHomeState();
}

class _AdminConsoleHomeState extends State<AdminConsoleHome> {
  final _client = Supabase.instance.client;
  int _tab = 0;
  bool _loading = true;

  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _coupons = [];
  List<Map<String, dynamic>> _tickets = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _auditLogs = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _client.from('products').select('id, name, sku, price, stock_quantity, is_active').order('created_at', ascending: false),
        _client.from('orders').select('id, order_number, total_amount, order_status, payment_status').order('created_at', ascending: false),
        _client.from('coupons').select('id, code, discount_type, discount_value, is_active').order('created_at', ascending: false),
        _client.from('support_tickets').select('id, subject, description, status').order('created_at', ascending: false),
        _client.from('setup_gallery_reports').select('id, setup_id, reason, status').order('created_at', ascending: false),
        _client.from('audit_logs').select('id, action, entity_type, created_at').order('created_at', ascending: false).limit(15),
      ]);
      if (mounted) {
        setState(() {
          _products = (results[0] as List).cast<Map<String, dynamic>>();
          _orders = (results[1] as List).cast<Map<String, dynamic>>();
          _coupons = (results[2] as List).cast<Map<String, dynamic>>();
          _tickets = (results[3] as List).cast<Map<String, dynamic>>();
          _reports = (results[4] as List).cast<Map<String, dynamic>>();
          _auditLogs = (results[5] as List).cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _audit(String action, String entityType, String entityId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    await _client.from('audit_logs').insert({
      'admin_id': uid,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
    });
  }

  @override
  Widget build(BuildContext context) {
    final revenue = _orders
        .where((o) => o['order_status'] != 'cancelled')
        .fold<double>(0, (s, o) => s + (double.tryParse(o['total_amount'].toString()) ?? 0));
    final lowStock = _products.where((p) => ((p['stock_quantity'] as num?) ?? 0) <= 5).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NEXORA ADMIN'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          IconButton(icon: const Icon(Icons.logout), onPressed: widget.onSignedOut),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AdminColors.surface,
        selectedItemColor: AdminColors.lime,
        unselectedItemColor: AdminColors.muted,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'KPIs'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping_outlined), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer_outlined), label: 'Promos'),
          BottomNavigationBarItem(icon: Icon(Icons.support_agent_outlined), label: 'Ops'),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: IndexedStack(
                index: _tab,
                children: [
                  _buildOverview(revenue, lowStock),
                  _buildInventory(),
                  _buildOrders(),
                  _buildPromos(),
                  _buildSupportAndModeration(),
                ],
              ),
            ),
    );
  }

  Widget _buildOverview(double revenue, int lowStock) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _KpiTile(label: 'Gross Revenue', value: AdminHelpers.formatInr(revenue), accent: AdminColors.lime),
            _KpiTile(label: 'Orders', value: '${_orders.length}'),
            _KpiTile(label: 'Active SKUs', value: '${_products.length}'),
            _KpiTile(label: 'Low Stock Alerts', value: '$lowStock', accent: lowStock > 0 ? AdminColors.warning : AdminColors.lime),
          ],
        ),
        const SizedBox(height: 18),
        Text('Recent Audit Logs', style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (_auditLogs.isEmpty)
          const Text('No audit actions recorded yet.', style: TextStyle(color: AdminColors.muted))
        else
          ..._auditLogs.map(
            (a) => ListTile(
              tileColor: AdminColors.card,
              title: Text('${a['action']} (${a['entity_type']})'),
              subtitle: Text('${a['created_at']}', style: const TextStyle(fontSize: 11, color: AdminColors.muted)),
            ),
          ),
      ],
    );
  }

  Widget _buildInventory() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final p = _products[i];
        final stock = (p['stock_quantity'] as num?)?.toInt() ?? 0;
        return ListTile(
          tileColor: AdminColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AdminColors.border)),
          title: Text(p['name'] as String),
          subtitle: Text('${p['sku']} • Stock: $stock • ${AdminHelpers.formatInr(num.parse(p['price'].toString()))}'),
          trailing: OutlinedButton(
            onPressed: () async {
              await _client.from('products').update({'stock_quantity': stock + 5}).eq('id', p['id']);
              await _client.from('inventory_logs').insert({
                'product_id': p['id'],
                'quantity_changed': 5,
                'change_reason': 'Mobile Admin restock +5',
              });
              await _audit('Restocked +5 units', 'product', p['id'] as String);
              _refresh();
            },
            child: const Text('+5'),
          ),
        );
      },
    );
  }

  Widget _buildOrders() {
    const statuses = ['order_placed', 'confirmed', 'packed', 'shipped', 'out_for_delivery', 'delivered', 'cancelled'];
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final o = _orders[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AdminColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AdminColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o['order_number'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                      '${AdminHelpers.formatInr(num.parse(o['total_amount'].toString()))} • ${o['payment_status']}',
                      style: const TextStyle(color: AdminColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              DropdownButton<String>(
                value: o['order_status'] as String,
                dropdownColor: AdminColors.card,
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (next) async {
                  if (next == null) return;
                  await _client.from('orders').update({'order_status': next}).eq('id', o['id']);
                  await _client.from('shipments').update({'shipment_status': next}).eq('order_id', o['id']);
                  await _audit('Order status -> $next', 'order', o['id'] as String);
                  _refresh();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPromos() {
    final codeCtrl = TextEditingController();
    final valCtrl = TextEditingController(text: '10');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AdminColors.border)),
          child: Row(
            children: [
              Expanded(child: TextField(controller: codeCtrl, decoration: const InputDecoration(hintText: 'Code (e.g. PRO20)'))),
              const SizedBox(width: 8),
              SizedBox(width: 72, child: TextField(controller: valCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '%'))),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  if (codeCtrl.text.trim().isEmpty) return;
                  await _client.from('coupons').insert({
                    'code': codeCtrl.text.trim().toUpperCase(),
                    'discount_type': 'percentage',
                    'discount_value': double.tryParse(valCtrl.text) ?? 10,
                    'minimum_order_amount': 1000,
                    'expiry_date': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
                    'is_active': true,
                  });
                  _refresh();
                },
                child: const Text('Add'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._coupons.map(
          (c) => ListTile(
            tileColor: AdminColors.card,
            title: Text(c['code'] as String, style: const TextStyle(color: AdminColors.lime, fontWeight: FontWeight.w700)),
            subtitle: Text('${c['discount_value']} (${c['discount_type']})'),
            trailing: Switch(
              value: c['is_active'] as bool? ?? false,
              onChanged: (val) async {
                await _client.from('coupons').update({'is_active': val}).eq('id', c['id']);
                _refresh();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupportAndModeration() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Support Tickets', style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (_tickets.isEmpty)
          const Text('No support tickets.', style: TextStyle(color: AdminColors.muted))
        else
          ..._tickets.map(
            (t) => ListTile(
              tileColor: AdminColors.card,
              title: Text(t['subject'] as String),
              subtitle: Text(t['description'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: TextButton(
                onPressed: () async {
                  await _client.from('support_tickets').update({'status': 'resolved'}).eq('id', t['id']);
                  _refresh();
                },
                child: Text((t['status'] as String).toUpperCase()),
              ),
            ),
          ),
        const SizedBox(height: 18),
        Text('Community Setup Reports', style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (_reports.isEmpty)
          const Text('No setup reports.', style: TextStyle(color: AdminColors.muted))
        else
          ..._reports.map(
            (r) => ListTile(
              tileColor: AdminColors.card,
              title: Text(r['reason'] as String),
              subtitle: Text('Status: ${r['status']}'),
              trailing: TextButton(
                onPressed: () async {
                  await _client.from('gaming_setups').update({'visibility': 'flagged'}).eq('id', r['setup_id']);
                  await _client.from('setup_gallery_reports').update({'status': 'action_taken'}).eq('id', r['id']);
                  await _audit('Flagged community setup', 'gaming_setup', r['setup_id'] as String);
                  _refresh();
                },
                child: const Text('Hide', style: TextStyle(color: AdminColors.error)),
              ),
            ),
          ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;
  const _KpiTile({required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(color: AdminColors.muted, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: accent ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
