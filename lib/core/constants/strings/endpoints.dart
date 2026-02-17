class ApiEndpoints {
  static const baseUrl = 'https://testnew.hasapp.online/api';
  static const login = '/user/login';
  static const logout = '/user/logout';
  static String getCompanies(int page) => '/companies?page=$page';
  static const String getOrderStatuses = '/order_statuses/all';
  static const String getProjectStatuses = '/project-statuses/all';
  static String getOrders(int page) => '/orders?page=$page';
  static String transactionCategories= '/cash_registers/all';


  static const refresh = '/user/refresh';
  static const user = '/user/me';
  static const profile = '/user/profile';
  static const company = '/user/current-company';
  static const setCompany = '/user/set-company';
  static const userCompanies = '/user/companies';
  static const orders = '/orders';
  static const transactions = '/transactions';
  static String orderTransactions(int id) => '/orders/$id/transactions';
  static String getTransactionsDetail(int id) => '/transactions/$id';
  static String getBalanceHistory(int id) => '/projects/$id/balance-history';
  static String getClientsBalanceHistory(int id) => '/clients/$id/balance-history';
  static String getUsersSalary(int id) => '/users/$id/salaries';

  static String getBalanceDetail(int id) => '/projects/$id/detailed-balance';
  static const companies = '/companies';
  static const services = '/services';
  static const String getUsers=  '/users';
  static const String getContacts =  '/contacts';
  static const String getWarehouseStock =  '/warehouse_stocks';
  static const String getWarehouseWrite =  '/warehouse_writeoffs';
  static const String getWarehouseReceipts =  '/warehouse_receipts';
  static const String getWarehouseMoves =  '/warehouse_movements';
  static const String getWarehouses =  '/warehouses/all';

  static const String getProducts =  '/products';
  static const String searchProducts =  '/products/search';
  static const String getCurrencies =  '/currency-history/currencies';
  static const String clients =  '/clients/all';
  static const String createClients =  '/clients';
  static const String getCategories =  '/categories/all';
  static const String projects =  '/projects/all';
  static const String projectDetail =  '/projects';
}
