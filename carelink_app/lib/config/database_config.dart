// PostgreSQL Database Configuration for CareLink App
class DatabaseConfig {
  // Default PostgreSQL connection settings
  // Update these values according to your PostgreSQL setup
  
  static const String host = 'localhost';
  static const int port = 5432;
  static const String database = 'CareLink';
  static const String username = 'postgres';
  static const String password = 'admin'; // Update with your PostgreSQL password
  
  // Connection settings
  static const bool sslEnabled = false;
  static const int connectionTimeoutSeconds = 30;
  static const int queryTimeoutSeconds = 30;
  
  // Pool settings (for production use)
  static const int maxConnections = 10;
  static const int minConnections = 2;
  
  // For development/testing with local PostgreSQL:
  // 1. Install PostgreSQL on your machine
  // 2. Create a database named 'CareLink'
  // 3. Update the username and password above
  // 4. Ensure PostgreSQL is running on localhost:5432
  
  // For production deployment:
  // 1. Update host to your production PostgreSQL server
  // 2. Enable SSL (set sslEnabled = true)
  // 3. Use environment variables for sensitive data
  // 4. Consider using connection pooling
}