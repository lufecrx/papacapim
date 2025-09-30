/// Strings de interface do usuário
class UIStrings {
  UIStrings._();

  // Títulos de telas
  static const String appTitle = 'Papacapim';
  static const String loginTitle = 'Entrar';
  static const String registerTitle = 'Cadastrar';
  static const String searchTitle = 'Buscar';
  static const String postTitle = 'Post';
  static const String createPostTitle = 'Novo post';
  static const String replyTitle = 'Responder';
  static const String editProfileTitle = 'Editar perfil';
  static const String deleteAccountConfirmTitle = 'Excluir conta';
  static const String deleteAccountPasswordTitle = 'Confirme sua senha';
  static const String searchUsersTabTitle = 'Usuários';
  static const String searchPostsTabTitle = 'Postagens';

  // Botões
  static const String loginButton = 'Entrar';
  static const String createAccountButton = 'Criar conta';
  static const String postButton = 'Postar';
  static const String replyButton = 'Responder';
  static const String tryAgainButton = 'Tentar novamente';
  static const String followButton = 'Seguir';
  static const String unfollowButton = 'Deixar de seguir';
  static const String editProfileButton = 'Editar perfil';
  static const String saveButton = 'Salvar';
  static const String cancelButton = 'Cancelar';
  static const String deleteAccountButton = 'Excluir conta';
  static const String confirmDeleteButton = 'Confirmar exclusão';
  static const String deletePostButton = 'Excluir postagem';

  // Links e navegação
  static const String noAccountLink = 'Não tem uma conta? Cadastre-se';

  // Placeholders e hints
  static const String loginHint = 'Digite seu login';
  static const String passwordHint = 'Digite sua senha';
  static const String nameHint = 'Digite seu nome completo';
  static const String confirmPasswordHint = 'Confirme sua senha';
  static const String searchUsersHint = 'Buscar usuários...';
  static const String searchPostsHint = 'Buscar postagens...';
  static const String writePostHint = 'O que você está pensando?';
  static const String newPasswordHint = 'Digite a nova senha (opcional)';
  static const String currentPasswordHint = 'Deixe em branco para manter a mesma';
  static const String profileUpdateLogoutWarning = 'Após salvar as alterações, você será deslogado automaticamente';
  static const String deleteAccountPasswordHint = 'Digite sua senha para confirmar';

  // Labels de campos
  static const String loginLabel = 'Login';
  static const String passwordLabel = 'Senha';
  static const String nameLabel = 'Nome';
  static const String confirmPasswordLabel = 'Confirmar senha';
  static const String newPasswordLabel = 'Nova senha';
  static const String currentDataLabel = 'Dados atuais';

  // Mensagens de feedback
  static const String accountCreatedSuccess = 'Conta criada com sucesso! Faça login para continuar.';
  static const String loginRequired = 'Por favor, faça login para continuar.';
  static const String profileUpdatedSuccess = 'Perfil atualizado com sucesso! Faça login novamente.';
  static const String profileUpdateInfo = 'Preencha apenas os campos que deseja alterar';
  static const String deleteAccountConfirmMessage = 'Tem certeza de que deseja excluir sua conta? Essa ação não poderá ser desfeita.';
  static const String deleteAccountPasswordMessage = 'Por segurança, confirme sua senha antes de prosseguir.';
  static const String accountDeletedSuccess = 'Conta excluída com sucesso!';
  static const String deletePostConfirmTitle = 'Excluir postagem';
  static const String deletePostConfirmMessage = 'Tem certeza de que deseja excluir esta postagem? Essa ação não poderá ser desfeita.';
  static const String postDeletedSuccess = 'Postagem excluída com sucesso!';

  // Estados vazios
  static const String noUsersFound = 'Nenhum usuário encontrado';
  static const String noPostsFound = 'Nenhum post encontrado';
  static const String typeToSearch = 'Digite para buscar usuários';
  static const String typeToSearchPosts = 'Digite para buscar posts';
  static const String noPostsYet = 'Seja o primeiro a postar algo!';
  static const String noRepliesYet = 'Seja o primeiro a responder!';
  static const String noFollowersYet = 'Ainda não há seguidores';

  // Indicadores de carregamento
  static const String loadingPosts = 'Carregando posts...';
  static const String loadingUsers = 'Carregando usuários...';
  static const String posting = 'Postando...';

  // Contadores e estatísticas
  static const String postsLabel = 'Posts';
  static const String followersLabel = 'Seguidores';

  // Formatação de tempo
  static const String justNow = 'agora';
  static const String minutesAgo = 'm';
  static const String hoursAgo = 'h';
  static const String daysAgo = 'd';

  // Confirmações e ações
  static String unfollowConfirmation(String username) => 'Você deixou de seguir @$username';
  static String followConfirmation(String username) => 'Você agora está seguindo @$username';
}
