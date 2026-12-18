import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/crypto_icon.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadDashboard();
    });
  }

  Future<void> _showAddCryptoDialog() async {
    final geckoCtrl = TextEditingController();
    final symbolCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final rankCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Ajouter une cryptomonnaie'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: geckoCtrl,
                decoration: const InputDecoration(
                  labelText: 'CoinGecko ID *',
                  hintText: 'ex: uniswap, cosmos, near',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: symbolCtrl,
                decoration: const InputDecoration(labelText: 'Symbole * (ex: UNI)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nom * (ex: Uniswap)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Prix initial USD (optionnel)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: rankCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Rang (optionnel)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (geckoCtrl.text.trim().isEmpty ||
                  symbolCtrl.text.trim().isEmpty ||
                  nameCtrl.text.trim().isEmpty) {
                return;
              }
              final admin = context.read<AdminProvider>();
              final market = context.read<MarketProvider>();
              final ok = await admin.addCrypto(
                coingeckoId: geckoCtrl.text.trim(),
                symbol: symbolCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                currentPrice: double.tryParse(priceCtrl.text),
                rank: int.tryParse(rankCtrl.text),
              );
              if (ok) {
                market.loadMarket(silent: true);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    geckoCtrl.dispose();
    symbolCtrl.dispose();
    nameCtrl.dispose();
    priceCtrl.dispose();
    rankCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final stats = admin.stats;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            IconButton(
              icon: const Icon(Icons.sync_rounded),
              tooltip: 'Synchroniser CoinGecko',
              onPressed: () async {
                final market = context.read<MarketProvider>();
                final messenger = ScaffoldMessenger.of(context);
                final count = await admin.syncNow();
                if (mounted) {
                  market.loadMarket(silent: true);
                  messenger.showSnackBar(
                    SnackBar(content: Text('Synchronisation terminée ($count actifs mis à jour)')),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: AppTheme.lossRed),
              tooltip: 'Se déconnecter',
              onPressed: () async {
                context.read<PortfolioProvider>().clear();
                await context.read<AuthProvider>().logout();
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryTeal,
            tabs: [
              Tab(icon: Icon(Icons.analytics_outlined), text: 'Stats'),
              Tab(icon: Icon(Icons.people_outline), text: 'Utilisateurs'),
              Tab(icon: Icon(Icons.currency_bitcoin), text: 'Catalogue'),
            ],
          ),
        ),
        body: admin.isLoading && stats == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  // Tab 1: App Statistics
                  RefreshIndicator(
                    onRefresh: () => admin.loadDashboard(),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (stats != null) ...[
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.45,
                            children: [
                              _StatTile('Utilisateurs', '${stats.totalUsers}', Icons.group, AppTheme.primaryTeal),
                              _StatTile('Comptes Actifs', '${stats.activeUsers}', Icons.verified_user, AppTheme.gainGreen),
                              _StatTile('Portefeuilles', '${stats.totalPortfolios}', Icons.account_balance_wallet, AppTheme.primaryBlue),
                              _StatTile('Transactions', '${stats.totalTransactions}', Icons.swap_horiz, AppTheme.warningAmber),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.attach_money, color: AppTheme.primaryTeal),
                              title: const Text('Volume total simulé'),
                              trailing: Text(
                                Formatters.currency(stats.totalSimulatedVolume),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.token, color: AppTheme.primaryBlue),
                              title: const Text('Cryptomonnaies actives / catalogue'),
                              trailing: Text(
                                '${stats.activeCryptos} / ${stats.totalCryptos}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Tab 2: Users Management
                  RefreshIndicator(
                    onRefresh: () => admin.loadDashboard(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: admin.users.length,
                      itemBuilder: (_, idx) {
                        final u = admin.users[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(u.fullName, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${u.email}\nRôle: ${u.role} · ${u.portfoliosCount} portefeuille(s)',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    u.role == 'ADMIN' ? Icons.admin_panel_settings : Icons.person_outline,
                                    color: u.role == 'ADMIN' ? AppTheme.warningAmber : AppTheme.textSecondary,
                                  ),
                                  tooltip: 'Changer le rôle',
                                  onPressed: () async {
                                    final ok = await admin.toggleUserRole(u);
                                    if (!ok && context.mounted && admin.error != null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(backgroundColor: AppTheme.lossRed, content: Text(admin.error!)),
                                      );
                                    }
                                  },
                                ),
                                Switch(
                                  value: u.enabled,
                                  activeThumbColor: AppTheme.gainGreen,
                                  onChanged: (_) async {
                                    final ok = await admin.toggleUserStatus(u);
                                    if (!ok && context.mounted && admin.error != null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(backgroundColor: AppTheme.lossRed, content: Text(admin.error!)),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Tab 3: Crypto Catalog Management
                  Scaffold(
                    floatingActionButton: FloatingActionButton.extended(
                      backgroundColor: AppTheme.primaryTeal,
                      foregroundColor: Colors.black,
                      onPressed: _showAddCryptoDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter Crypto'),
                    ),
                    body: RefreshIndicator(
                      onRefresh: () => admin.loadDashboard(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                        itemCount: admin.cryptos.length,
                        itemBuilder: (_, idx) {
                          final c = admin.cryptos[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CryptoIcon(symbol: c.symbol, imageUrl: c.imageUrl, size: 38),
                              title: Text('${c.name} (${c.symbol})', style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                '${c.coingeckoId} · ${Formatters.currency(c.currentPrice)}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: c.active,
                                    activeThumbColor: AppTheme.primaryTeal,
                                    onChanged: (_) async {
                                      await admin.toggleCryptoActive(c);
                                      if (context.mounted) {
                                        context.read<MarketProvider>().loadMarket(silent: true);
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppTheme.lossRed),
                                    onPressed: () async {
                                      await admin.deleteCrypto(c.id);
                                      if (context.mounted) {
                                        context.read<MarketProvider>().loadMarket(silent: true);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
