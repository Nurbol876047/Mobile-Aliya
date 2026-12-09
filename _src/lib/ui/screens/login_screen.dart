import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = context
        .read<AppState>()
        .signIn(_loginController.text, _passwordController.text);
    if (!ok) {
      setState(() => _error = tr('auth.error'));
    }
  }

  Future<void> _chooseLang(BuildContext context, AppState s) async {
    final picked = await showDialog<Lang>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(tr('prof.chooseLang')),
        children: Lang.values
            .map((l) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, l),
                  child: Row(
                    children: [
                      Icon(
                        l == s.lang
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color: l == s.lang ? C.green : onSurfaceMuted(context),
                      ),
                      const SizedBox(width: 10),
                      Text(l.label,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
    if (picked != null) await s.setLang(picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = onSurfaceMuted(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: InkWell(
                      onTap: s.reopenOnboarding,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: dark ? C.greenSoftDark : C.greenSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome,
                                size: 15,
                                color: dark ? C.greenDarkTheme : C.greenInk),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                tr('onb.replay'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: dark ? C.textDark : C.greenInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _chooseLang(context, s),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: dark ? C.cardDark : C.card,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: dark ? C.lineDark : C.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.language,
                              size: 16,
                              color: dark ? C.greenDarkTheme : C.green),
                          const SizedBox(width: 5),
                          Text(s.lang.label,
                              style: const TextStyle(
                                  fontSize: 12.5, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Center(child: QunarLogo(size: 92, radius: 28)),
              const SizedBox(height: 12),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: dark ? C.greenSoftDark : C.greenSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'QUNAR',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                      color: dark ? C.greenDarkTheme : C.greenInk,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr('auth.title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 25, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                tr('auth.subtitle'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: muted, fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('auth.login'),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: dark ? C.textDark : C.greenInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        key: const Key('login_username_field'),
                        controller: _loginController,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          hintText: tr('auth.loginHint'),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        tr('auth.password'),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: dark ? C.textDark : C.greenInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        key: const Key('login_password_field'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: tr('auth.passwordHint'),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            icon: Icon(_obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                          ),
                        ),
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: dark ? C.claySoftDark : C.claySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline,
                                  size: 18,
                                  color: dark ? C.clayInkDark : C.clayInk),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    color: dark ? C.clayInkDark : C.clayInk,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const Key('login_submit_button'),
                        onPressed: _submit,
                        child: Text(tr('auth.signIn')),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
