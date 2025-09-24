import 'reflect-metadata';
import 'dotenv/config';
import { AppDataSource } from '../database';

async function runMigrations() {
  try {
    await AppDataSource.initialize();
    console.log('Database connected');
    
    // Run any pending migrations
    await AppDataSource.runMigrations();
    console.log('Migrations completed');
    
    process.exit(0);
  } catch (error) {
    console.error('Migration failed:', error);
    process.exit(1);
  }
}

runMigrations();