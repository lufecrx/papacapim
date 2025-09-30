import 'package:flutter/material.dart';
import '../../../core/models/models.dart';
import '../../../core/constants/constants.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/presentation/login_screen.dart';

class EditProfileScreen extends StatefulWidget {
  final User currentUser;

  const EditProfileScreen({super.key, required this.currentUser});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _deletePasswordController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _isDeletingAccount = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    _loginController.text = widget.currentUser.login;
    _nameController.text = widget.currentUser.name;
  }

  @override
  void dispose() {
    _loginController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _deletePasswordController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (_isDeletingAccount) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Só envia campos que foram modificados
      String? newLogin = _loginController.text.trim() != widget.currentUser.login
          ? _loginController.text.trim()
          : null;
      
      String? newName = _nameController.text.trim() != widget.currentUser.name
          ? _nameController.text.trim()
          : null;
      
      String? newPassword = _passwordController.text.isNotEmpty
          ? _passwordController.text
          : null;
      
      String? passwordConfirmation = _confirmPasswordController.text.isNotEmpty
          ? _confirmPasswordController.text
          : null;

      // Se nenhum campo foi alterado, não faz nada
      if (newLogin == null && newName == null && newPassword == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nenhuma alteração foi feita'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      await _authService.updateCurrentUser(
        login: newLogin,
        name: newName,
        password: newPassword,
        passwordConfirmation: passwordConfirmation,
      );

      if (mounted) {
        // Mostra mensagem de sucesso
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(UIStrings.profileUpdatedSuccess),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Aguarda um pouco para o usuário ver a mensagem
        await Future.delayed(const Duration(seconds: 2));

        // Faz logout do usuário
        await _authService.logout();

        // Redireciona para a tela de login removendo todas as telas da pilha
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorMessages.withDetails(
              ErrorMessages.profileUpdateError,
              e.toString(),
            )),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onDeleteAccountPressed() async {
    if (_isDeletingAccount) return;

    final confirmed = await _showDeleteConfirmationDialog();
    if (confirmed != true) return;

    final password = await _showPasswordConfirmationDialog();
    if (password == null) return;

    await _performDeleteAccount(password);
  }

  Future<bool?> _showDeleteConfirmationDialog() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Text(UIStrings.deleteAccountConfirmTitle),
          content: const Text(UIStrings.deleteAccountConfirmMessage),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.secondary,
                foregroundColor: theme.colorScheme.onSecondary,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(UIStrings.cancelButton),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(UIStrings.confirmDeleteButton),
            ),
          ],
        );
      },
    );
  }

  Future<String?> _showPasswordConfirmationDialog() async {
    String? errorText;
    bool obscurePassword = true;

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(UIStrings.deleteAccountPasswordTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(UIStrings.deleteAccountPasswordMessage),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _deletePasswordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: UIStrings.passwordLabel,
                      hintText: UIStrings.deleteAccountPasswordHint,
                      prefixIcon: const Icon(Icons.lock_outline),
                      errorText: errorText,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondary,
                    foregroundColor: theme.colorScheme.onSecondary,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(UIStrings.cancelButton),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                  onPressed: () {
                    final password = _deletePasswordController.text.trim();
                    if (password.isEmpty) {
                      setState(() {
                        errorText = ErrorMessages.fieldRequired;
                      });
                      return;
                    }
                    Navigator.of(dialogContext).pop(password);
                  },
                  child: const Text(UIStrings.confirmDeleteButton),
                ),
              ],
            );
          },
        );
      },
    );

    _deletePasswordController.clear();
    return result;
  }

  Future<void> _performDeleteAccount(String password) async {
    setState(() {
      _isDeletingAccount = true;
    });

    try {
      await _authService.deleteAccount(password);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(UIStrings.accountDeletedSuccess),
          backgroundColor: Colors.green,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 400));

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeletingAccount = false;
      });

      final rawMessage = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            rawMessage.isNotEmpty
                ? rawMessage
                : ErrorMessages.deleteAccountError,
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String? _validateLogin(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    if (value.trim().length < 3) {
      return 'Login deve ter pelo menos 3 caracteres';
    }
    return null;
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    if (value.trim().length < 2) {
      return 'Nome deve ter pelo menos 2 caracteres';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    // Senha é opcional na edição
    if (value != null && value.isNotEmpty && value.length < 6) {
      return ErrorMessages.passwordTooShort;
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    // Se tem senha, deve ter confirmação
    if (_passwordController.text.isNotEmpty) {
      if (value == null || value.isEmpty) {
        return 'Confirme a nova senha';
      }
      if (value != _passwordController.text) {
        return ErrorMessages.passwordsDoNotMatch;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(UIStrings.editProfileTitle),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Informação sobre os dados atuais
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UIStrings.currentDataLabel,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.person_outline, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Login: ${widget.currentUser.login}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  'Nome: ${widget.currentUser.name}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Informativo
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        UIStrings.profileUpdateInfo,
                        style: TextStyle(color: Colors.blue[700]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Campo Login
              TextFormField(
                controller: _loginController,
                decoration: const InputDecoration(
                  labelText: UIStrings.loginLabel,
                  hintText: UIStrings.loginHint,
                  prefixIcon: Icon(Icons.person),
                ),
                validator: _validateLogin,
                enabled: !_isLoading && !_isDeletingAccount,
              ),
              const SizedBox(height: 16),

              // Campo Nome
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: UIStrings.nameLabel,
                  hintText: UIStrings.nameHint,
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: _validateName,
                enabled: !_isLoading && !_isDeletingAccount,
              ),
              const SizedBox(height: 24),

              // Seção de senha
              Text(
                'Alterar senha (opcional)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                UIStrings.currentPasswordHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),

              // Campo nova senha
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: UIStrings.newPasswordLabel,
                  hintText: UIStrings.newPasswordHint,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                obscureText: _obscurePassword,
                validator: _validatePassword,
                enabled: !_isLoading && !_isDeletingAccount,
                onChanged: (value) {
                  // Limpa confirmação se senha for alterada
                  if (_confirmPasswordController.text.isNotEmpty) {
                    setState(() {
                      _confirmPasswordController.clear();
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Campo confirmar nova senha
              TextFormField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(
                  labelText: UIStrings.confirmPasswordLabel,
                  hintText: UIStrings.confirmPasswordHint,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
                obscureText: _obscureConfirmPassword,
                validator: _validateConfirmPassword,
                enabled: !_isLoading && !_isDeletingAccount,
              ),
              const SizedBox(height: 32),

              // Aviso sobre logout
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[300]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_outlined, color: Colors.amber[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        UIStrings.profileUpdateLogoutWarning,
                        style: TextStyle(color: Colors.amber[800]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Botão salvar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: (_isLoading || _isDeletingAccount) ? null : _updateProfile,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isLoading ? 'Salvando...' : UIStrings.saveButton,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: Colors.grey[300]),
              const SizedBox(height: 16),
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: (_isLoading || _isDeletingAccount)
                      ? null
                      : _onDeleteAccountPressed,
                  icon: _isDeletingAccount
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.delete_forever_outlined),
                  label: Text(
                    UIStrings.deleteAccountButton,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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
