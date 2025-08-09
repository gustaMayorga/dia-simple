class Token {
  final String access_token;
  final String token_type;
  final int user_id;

  Token({
    required this.access_token,
    required this.token_type,
    required this.user_id,
  });

  factory Token.fromJson(Map<String, dynamic> json) {
    return Token(
      access_token: json['access_token'],
      token_type: json['token_type'],
      user_id: json['user_id'],
    );
  }
}
