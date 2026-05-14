class AppDB {
  static DB_VERSION = 3;

  initDb(_context: Context) {
    // Database now lives in local MySQL via HTTP API.
    console.info('AppDB initialized in MySQL API mode.');
  }
}

export default new AppDB();
