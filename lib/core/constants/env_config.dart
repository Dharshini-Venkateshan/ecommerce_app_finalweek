

class EnvConfig {
  
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://pyvchxpxwxjiubzirxse.supabase.co', 
  );

  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB5dmNoeHB4d3hqaXViemlyeHNlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk2OTM4NDksImV4cCI6MjA4NTI2OTg0OX0.HA1-6DFnTOV4fcKw6R7npUlcPWiAZy4bq3IdbrVGwvM', 
  );

  
  static const String sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: 'https://991f1d375b5fc325bc55329232c0b514@o4510804092846080.ingest.us.sentry.io/4510804093894656', 
  );

  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
}
