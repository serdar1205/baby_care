class ApiEndpoints {
  static const baseUrl = 'http://192.168.50.72:8000/api';
  static const register = '/register';
  static const login = '/login';



  static const logout = '/user/logout';
  static const rootCategories = '/article-categories/roots';


  static String articleSubCategories(int id) => '/article-categories/$id/children';

}
