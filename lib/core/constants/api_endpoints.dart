class ApiEndpoints {
  static const baseUrl = "http://10.0.2.2:5094/api";

  static const login = "$baseUrl/auth/login";
  static const register = "$baseUrl/auth/register";

  static const dailyLogs = "$baseUrl/dailylogs";
  static const journals = "$baseUrl/journals";
  static const recommendations = "$baseUrl/recommendations";
  static const badges = "$baseUrl/badges";
  static const leaderboard = "$baseUrl/leaderboard";
}
