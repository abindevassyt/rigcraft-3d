import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/ambient_mesh_background.dart';
import '../../../core/widgets/glass_surface.dart';
import 'auth_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();

  final _signupEmailCtrl = TextEditingController();
  final _signupUserCtrl = TextEditingController();
  final _signupPassCtrl = TextEditingController();
  String _signupRole = 'BUILDER';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailCtrl.dispose();
    _loginPassCtrl.dispose();
    _signupEmailCtrl.dispose();
    _signupUserCtrl.dispose();
    _signupPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final notifier = ref.read(authProvider.notifier);

    return AmbientMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/rigcraft_logo.jpg',
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              const Text('RigCraft 3D — Welcome'),
            ],
          ),
          bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.login), text: 'Login'),
            Tab(icon: Icon(Icons.person_add_outlined), text: 'Sign Up'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            tween: Tween<double>(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: GlassSurface(
              tier: GlassTier.panel,
              padding: EdgeInsets.zero,
              child: TabBarView(
            controller: _tabController,
            children: [
              // LOGIN TAB
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/images/rigcraft_logo.jpg',
                          width: 92,
                          height: 92,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  if (auth.isAuthenticated)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.verified_user),
                        title: Text('Signed in as ${auth.username}'),
                        subtitle: Text('${auth.email} • ${auth.role}'),
                        trailing: TextButton(
                          onPressed: notifier.signOut,
                          child: const Text('Sign Out'),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _loginEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _loginPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      auth.error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            final ok = await notifier.login(
                              email: _loginEmailCtrl.text.trim(),
                              password: _loginPassCtrl.text,
                            );
                            if (ok && context.mounted) {
                              context.go('/home');
                            }
                          },
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Login'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      notifier.continueAsGuest();
                      context.go('/home');
                    },
                    child: const Text('Continue as Guest'),
                  ),
                ],
              ),
              // SIGN UP TAB
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextField(
                    controller: _signupUserCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _signupEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _signupPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password (min 6 chars)',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _signupRole,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Account Role',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'BUILDER',
                        child: Text('Registered Builder'),
                      ),
                      DropdownMenuItem(
                        value: 'CREATOR',
                        child: Text('Verified Creator'),
                      ),
                      DropdownMenuItem(
                        value: 'VENDOR',
                        child: Text('Retailer / Vendor Partner'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _signupRole = v);
                    },
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      auth.error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            final ok = await notifier.signUp(
                              email: _signupEmailCtrl.text.trim(),
                              username: _signupUserCtrl.text.trim(),
                              password: _signupPassCtrl.text,
                              role: _signupRole,
                            );
                            if (ok && context.mounted) {
                              context.go('/home');
                            }
                          },
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create Account'),
                  ),
                ],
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
}
