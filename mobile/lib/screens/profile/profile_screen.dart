import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/portfolio_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  String _currency = 'USD';
  bool _initializedFromUser = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(AuthProvider auth) async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: AppTheme.lossRed, content: Text('Nom invalide')),
      );
      return;
    }
    final ok = await auth.updateProfile(fullName: name, preferredCurrency: _currency);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ok ? AppTheme.gainGreen : AppTheme.lossRed,
        content: Text(
          ok ? 'Profil mis à jour' : (auth.error ?? 'Erreur'),
          style: TextStyle(color: ok ? Colors.black : Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Future<void> _showPasswordDialog(AuthProvider auth) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Changer le mot de passe'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mot de passe actuel'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Nouveau mot de passe (min 6 car.)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final ok = await auth.changePassword(
                currentPassword: currentCtrl.text,
                newPassword: newCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: ok ? AppTheme.gainGreen : AppTheme.lossRed,
                    content: Text(
                      ok ? 'Mot de passe modifié' : (auth.error ?? 'Erreur'),
                      style: TextStyle(color: ok ? Colors.black : Colors.white),
                    ),
                  ),
                );
              }
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
    currentCtrl.dispose();
    newCtrl.dispose();
  }

  Future<void> _showServerDialog(AuthProvider auth) async {
    final ctrl = TextEditingController(text: auth.serverUrl);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Serveur API Spring Boot'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'URL de base'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              await auth.updateServerUrl(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user != null && !_initializedFromUser) {
      _nameController.text = user.fullName;
      _currency = user.preferredCurrency;
      _initializedFromUser = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Paramètres', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: user == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: const BoxDecoration(
                            gradient: AppTheme.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF041418),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(user.email, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: (user.isAdmin ? AppTheme.warningAmber : AppTheme.primaryTeal)
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  user.isAdmin ? 'ADMINISTRATEUR' : 'UTILISATEUR',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: user.isAdmin ? AppTheme.warningAmber : AppTheme.primaryTeal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Edit Personal Info (BF03)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Informations personnelles',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Nom complet'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: ['USD', 'EUR', 'MAD'].contains(_currency) ? _currency : 'USD',
                          decoration: const InputDecoration(labelText: 'Devise d\'affichage'),
                          items: const [
                            DropdownMenuItem(value: 'USD', child: Text('USD (\$)')),
                            DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                            DropdownMenuItem(value: 'MAD', child: Text('MAD (DH)')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _currency = v);
                          },
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: auth.isLoading ? null : () => _saveProfile(auth),
                          child: const Text('Enregistrer les modifications'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.lock_reset_outlined),
                        title: const Text('Modifier le mot de passe'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showPasswordDialog(auth),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.dns_outlined),
                        title: const Text('Serveur API Backend'),
                        subtitle: Text(auth.serverUrl, style: const TextStyle(fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showServerDialog(auth),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: const [
                        Icon(Icons.info_outline, color: AppTheme.primaryTeal),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'CryptoTrack réalise uniquement des simulations d\'investissements virtuels. Aucune transaction financière réelle n\'est effectuée.',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.lossRed,
                    side: const BorderSide(color: AppTheme.lossRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Se déconnecter'),
                  onPressed: () async {
                    context.read<PortfolioProvider>().clear();
                    await auth.logout();
                  },
                ),
              ],
            ),
    );
  }
}
