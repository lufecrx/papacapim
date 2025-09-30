/// Mensagens de erro da aplicação
class ErrorMessages {
  ErrorMessages._();

  // Erros de autenticação
  static const String loginFailed = 'Falha no login';
  static const String registrationFailed = 'Falha no registro';
  static const String updateFailed = 'Falha na atualização';
  static const String passwordsDoNotMatch = 'As senhas não coincidem';
  static const String userNotAuthenticated = 'Usuário não autenticado';
  static const String logoutError = 'Erro ao fazer logout';
  static const String profileUpdateError = 'Erro ao atualizar perfil';
  static const String deleteAccountError = 'Erro ao excluir conta';

  // Erros de rede e API
  static const String serverDataProcessingError = 'Erro ao processar dados do servidor';
  static const String serverListProcessingError = 'Erro ao processar lista do servidor';
  static const String serverResponseProcessingError = 'Erro ao processar resposta do servidor';
  static const String unknownError = 'Erro desconhecido';
  static const String networkError = 'Erro de conexão';

  // Erros de dados
  static const String invalidIdValue = 'Valor inválido para ID';
  static const String idCannotBeNull = 'ID não pode ser null';
  static const String invalidDateTimeValue = 'Valor inválido para DateTime';
  static const String dateTimeCannotBeNull = 'DateTime não pode ser null';
  static const String invalidListItem = 'Item inválido na lista';

  // Erros de posts
  static const String createPostError = 'Erro ao criar post';
  static const String loadRepliesError = 'Erro ao carregar respostas';
  static const String likeError = 'Erro ao curtir';
  static const String deletePostError = 'Erro ao excluir postagem';

  // Erros de busca e usuários
  static const String searchError = 'Erro na busca';
  static const String followersProcessingError = 'Erro ao processar lista de seguidores';
  static const String likeNotFound = 'Like not found';
  static const String unknownUnfollowError = 'Erro desconhecido ao desfazer seguimento';

  // Erros de validação
  static const String fieldRequired = 'Este campo é obrigatório';
  static const String invalidEmailFormat = 'Formato de email inválido';
  static const String passwordTooShort = 'Senha muito curta';
  static const String usernameInvalid = 'Nome de usuário inválido';
  static const String userNotFound = "Usuário não encontrado. Faça login novamente.";
  static const String profileLoadError = 'Erro ao carregar perfil';

  // Formatadores de erro específicos
  static String withDetails(String baseMessage, String details) => '$baseMessage: $details';
  static String withStatusCode(String baseMessage, int statusCode) => '$baseMessage (Status: $statusCode)';
  static String followActionError(bool isFollowing, String details) => 
      'Erro ao ${isFollowing ? 'parar de seguir' : 'seguir'}: $details';
}
