#!/usr/bin/env node

/**
 * Setup Script for TechStream Portal
 * Automates initial configuration and setup
 */

const fs = require('fs');
const path = require('path');
const readline = require('readline');

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

const question = (query) => new Promise((resolve) => rl.question(query, resolve));

const logger = {
  info: (msg) => console.log(`ℹ️  ${msg}`),
  success: (msg) => console.log(`✅ ${msg}`),
  warn: (msg) => console.warn(`⚠️  ${msg}`),
  error: (msg) => console.error(`❌ ${msg}`),
};

async function setup() {
  console.log(`
╔════════════════════════════════════════════╗
║  TechStream Portal - Setup Wizard          ║
║  Node.js + PostgreSQL Migration            ║
╚════════════════════════════════════════════╝
  `);

  try {
    // Step 1: Check Node.js and npm
    logger.info('Checking prerequisites...');
    const nodeVersion = process.version;
    logger.success(`Node.js ${nodeVersion} detected`);

    // Step 2: Check if directories exist
    logger.info('Checking project structure...');
    const dirs = ['server', 'migrations', 'seeds', 'uploads', 'server/config', 'server/middleware', 'server/models', 'server/controllers', 'server/routes'];
    
    for (const dir of dirs) {
      const dirPath = path.join(__dirname, dir);
      if (!fs.existsSync(dirPath)) {
        fs.mkdirSync(dirPath, { recursive: true });
        logger.success(`Created directory: ${dir}`);
      }
    }

    // Step 3: Create .gitkeep in uploads
    const gitkeepPath = path.join(__dirname, 'uploads', '.gitkeep');
    if (!fs.existsSync(gitkeepPath)) {
      fs.writeFileSync(gitkeepPath, '');
      logger.success('Created uploads/.gitkeep');
    }

    // Step 4: Prompt for environment variables
    console.log(`\n📋 Environment Configuration\n`);
    
    const envExists = fs.existsSync(path.join(__dirname, '.env'));
    if (envExists) {
      logger.warn('.env file already exists');
      const overwrite = await question('Overwrite existing .env? (y/n): ');
      if (overwrite.toLowerCase() !== 'y') {
        logger.info('Skipping .env creation');
      } else {
        await createEnvFile();
      }
    } else {
      await createEnvFile();
    }

    // Step 5: Install dependencies
    console.log(`\n📦 Installing Dependencies\n`);
    const installDeps = await question('Install npm dependencies? (y/n): ');
    if (installDeps.toLowerCase() === 'y') {
      logger.info('Running: npm install');
      const { execSync } = require('child_process');
      try {
        execSync('npm install', { stdio: 'inherit' });
        logger.success('Dependencies installed');
      } catch (error) {
        logger.error('Failed to install dependencies');
      }
    }

    // Step 6: Display next steps
    console.log(`\n🎉 Setup Complete!\n`);
    console.log(`📖 Next Steps:`);
    console.log(`
  1. Update .env with your PostgreSQL credentials:
     nano .env

  2. Create PostgreSQL database:
     psql -U postgres -c "CREATE DATABASE techstream_portal;"

  3. Run database migrations:
     npm run migrate

  4. Seed initial data (optional):
     npm run seed

  5. Start the development server:
     npm run dev

  6. Open frontend (in another terminal):
     python -m http.server 5500

  7. Open http://localhost:5500 in your browser
    `);

    logger.info('For detailed guide, see: QUICKSTART.md');
    logger.info('For detailed documentation, see: MIGRATION_GUIDE.md');

    rl.close();
  } catch (error) {
    logger.error(`Setup failed: ${error.message}`);
    rl.close();
    process.exit(1);
  }
}

async function createEnvFile() {
  console.log('Configure your environment variables:\n');

  const dbHost = await question('Database Host (localhost): ') || 'localhost';
  const dbPort = await question('Database Port (5432): ') || '5432';
  const dbName = await question('Database Name (techstream_portal): ') || 'techstream_portal';
  const dbUser = await question('Database User (techstream_user): ') || 'techstream_user';
  const dbPassword = await question('Database Password: ') || 'secure_password';
  const port = await question('Server Port (3000): ') || '3000';
  const jwtSecret = await question('JWT Secret (auto-generated): ') || generateRandomString(32);
  const nodeEnv = await question('Environment (development): ') || 'development';
  const corsOrigin = await question('CORS Origin (http://localhost:5500): ') || 'http://localhost:5500';

  const envContent = `# ===========================
# TechStream Portal Environment Variables
# ===========================
# Server
NODE_ENV=${nodeEnv}
PORT=${port}
SERVER_URL=http://localhost:${port}

# Database
DB_HOST=${dbHost}
DB_PORT=${dbPort}
DB_NAME=${dbName}
DB_USER=${dbUser}
DB_PASSWORD=${dbPassword}
DB_POOL_MIN=2
DB_POOL_MAX=20

# JWT
JWT_SECRET=${jwtSecret}
JWT_EXPIRE=7d
JWT_REFRESH_SECRET=${generateRandomString(32)}
JWT_REFRESH_EXPIRE=30d

# Session
SESSION_SECRET=${generateRandomString(32)}

# File Upload
UPLOAD_DIR=./uploads
MAX_FILE_SIZE=52428800
ALLOWED_FILE_TYPES=pdf,doc,docx,xls,xlsx,ppt,pptx,jpg,jpeg,png,gif

# CORS
CORS_ORIGIN=${corsOrigin}

# Rate Limiting
RATE_LIMIT_WINDOW=15
RATE_LIMIT_MAX_REQUESTS=100

# Frontend URL
FRONTEND_URL=http://localhost:5500

# Pagination
DEFAULT_PAGE_SIZE=12
MAX_PAGE_SIZE=100
`;

  fs.writeFileSync(path.join(__dirname, '.env'), envContent);
  logger.success('.env file created');
}

function generateRandomString(length) {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  let result = '';
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
}

// Run setup
setup();
