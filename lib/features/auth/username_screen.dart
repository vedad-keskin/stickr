import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/account_layout.dart';
import 'package:stickr/services/auth_service.dart';

class UsernameScreen extends StatefulWidget {
  final bool requiredSetup;
  const UsernameScreen({super.key, this.requiredSetup = false});
  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<AuthService>().username ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final auth = context.read<AuthService>();
    if (auth.isLoading || !_form.currentState!.validate()) return;
    if (await auth.saveUsername(_name.text) &&
        mounted &&
        !widget.requiredSetup) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    return AccountLayout(
      title: context.tr(
        widget.requiredSetup ? 'CHOOSE YOUR USERNAME' : 'EDIT USERNAME',
      ),
      showBack: !widget.requiredSetup,
      busy: auth.isLoading,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.person_outline,
              color: AppColors.pitchGreenGlow,
              size: 48,
            ),
            const SizedBox(height: 20),
            Text(
              context.tr('Your name in Stickr. You can change it in Account.'),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              enabled: !auth.isLoading,
              style: GoogleFonts.orbitron(
                color: AppColors.brandCream,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                labelText: context.tr('USERNAME'),
                helperText: context.tr(
                  '3–64 characters. Duplicate names are allowed.',
                ),
                helperMaxLines: 3,
                errorMaxLines: 3,
                counterText: '',
              ),
              maxLength: AuthService.maxUsernameLength,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              validator: (value) {
                final error = AuthService.validateUsername(value ?? '');
                return error == null ? null : context.tr(error);
              },
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 20),
            if (auth.profileError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    context.tr(auth.profileError!),
                    style: GoogleFonts.orbitron(
                      color: AppColors.error,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            FilledButton(
              onPressed: auth.isLoading ? null : _save,
              child: Text(
                context.tr(
                  widget.requiredSetup ? 'SAVE & CONTINUE' : 'SAVE USERNAME',
                ),
              ),
            ),
            if (auth.isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
