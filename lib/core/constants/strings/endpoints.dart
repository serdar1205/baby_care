class ApiEndpoints {
  static const baseUrl = 'http://192.168.50.72:8000/api';
  static const register = '/register';
  static const login = '/login';

  static const logout = '/logout';
  static const profile = '/profile';
  static const rootCategories = '/article-categories/roots';
  static const newArticles = '/new-articles';

  static String articleSubCategories(int id) =>
      '/article-categories/$id/children';
  static String articles(int id) => '/articles?category_id=$id';
  static String articleDetail(int id) => '/articles/$id';
  static String articleLike(int id) => '/articles/$id/like';
  static String articleRead(int id) => '/articles/$id/read';
  static String banners(String type) => '/slides?type=$type';

  static String mediaItem(int id) => '/media-files/$id';
  static String mediaFileLike(int id) => '/media-files/$id/like';

  static String mediaCategories(String type) => '/media/categories?type=$type';
  static String mediaFiles(
    int categoryMediaId, {
    int page = 1,
    int perPage = 15,
  }) =>
      '/media-files?category_media_id=$categoryMediaId&page=$page&per_page=$perPage';
}

/**
  {"success":true,
  "data":{"id":4,
  "title":"fff",
  "stream_url":"http:\/\/192.168.50.72:8000\/api\/stream\/media-files\/iY8RKevzbTf4GHBy7D3n6UFskwLfybIO17K0x09z.mp3",
  "category_media_id":2,
  "category":{"id":2,"title":"test tm","type":"video"},
  "view_count":0,
  "like_count":0}}
 */
