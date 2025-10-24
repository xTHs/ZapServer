import 'reflect-metadata';
import 'dotenv/config';
import { AppDataSource } from '../database';
import { validateEnvVars } from '../../utils/validation';

async function runMigrations() {
  console.log('🚀 Starting migration process...');
  
  try {
    // Validate environment variables first
    console.log('📋 Validating environment variables...');
    validateEnvVars();
    
    // Initialize database connection
    console.log('🔌 Connecting to database...');
    await AppDataSource.initialize();
    console.log('✅ Database connected successfully');

    // Check for pending migrations
    console.log('🔍 Checking for pending migrations...');
    const pendingMigrations = await AppDataSource.showMigrations();
    
    if (pendingMigrations && pendingMigrations.length > 0) {
      console.log(`📦 Found ${pendingMigrations.length} pending migrations`);
      
      // Run migrations
      console.log('⚡ Running migrations...');
      const migrations = await AppDataSource.runMigrations();
      
      if (migrations.length > 0) {
        console.log('✅ Migrations completed successfully:');
        migrations.forEach(migration => {
          console.log(`  - ${migration.name}`);
        });
      } else {
        console.log('ℹ️  No migrations were executed');
      }
    } else {
      console.log('ℹ️  No pending migrations found');
    }

    // Close connection
    await AppDataSource.destroy();
    console.log('🔚 Migration process completed successfully');
    process.exit(0);
    
  } catch (error: any) {
    console.error('❌ Migration failed:');
    console.error('Error:', error.message);
    
    if (error.stack) {
      console.error('Stack trace:', error.stack);
    }
    
    // Attempt to close connection if it was opened
    try {
      if (AppDataSource.isInitialized) {
        await AppDataSource.destroy();
      }
    } catch (closeError) {
      console.error('Failed to close database connection:', closeError);
    }
    
    process.exit(1);
  }
}

// Handle process signals
process.on('SIGINT', async () => {
  console.log('\n🛑 Migration interrupted by user');
  try {
    if (AppDataSource.isInitialized) {
      await AppDataSource.destroy();
    }
  } catch (error) {
    console.error('Error during cleanup:', error);
  }
  process.exit(1);
});

runMigrations();
