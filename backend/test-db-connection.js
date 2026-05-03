const { PrismaClient } = require('@prisma/client');
require('dotenv').config();

const prisma = new PrismaClient({
  log: ['error', 'warn'],
});

async function testConnection() {
  try {
    console.log('\n🔍 Testing database connection...');
    console.log('DATABASE_URL:', process.env.DATABASE_URL ? '✓ Set' : '✗ Not set');
    
    await prisma.$connect();
    console.log('✓ Database connected successfully\n');
    
    await prisma.$disconnect();
    process.exit(0);
  } catch (error) {
    console.error('\n✗ Database connection failed:');
    console.error('Error:', error.message);
    console.error('\n💡 Possible solutions:');
    console.error('   1. Check if Aiven database service is running');
    console.error('   2. Verify DATABASE_URL in .env file');
    console.error('   3. Check firewall/network settings\n');
    await prisma.$disconnect();
    process.exit(1);
  }
}

testConnection();
