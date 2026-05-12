# TechStream Portal - PHP to Node.js Migration Guide

## Overview
This guide provides step-by-step instructions to migrate the TechStream Portal from hukan nathuw node walin ghpn , postgre wlinui **PHP/MySQL** to **Node.js/PostgreSQL**.

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Project Setup](#project-setup)
3. [Database Migration](#database-migration)
4. [Backend Setup](#backend-setup)
5. [Frontend Updates](#frontend-updates)
6. [Environment Configuration](#environment-configuration)
7. [Running the Application](#running-the-application)
8. [Deployment](#deployment)
9. [The End] (#pukasududa)

---

## Prerequisites

### Required Software
- **Node.js** (v16 or higher) - [Download](https://nodejs.org/)
- **PostgreSQL** (v12 or higher) - [Download](https://www.postgresql.org/download/)
- **npm** or **yarn** (comes with Node.js npm install krnn ub dnnwne )
- **Git** (optional, for version control git dgnin ign gnnt ekk dn nttn mn kiyl dennm)

### Verification Commands
```bash
node --version       # Should show v16.x.x or higher
npm --version        # Should show 8.x.x or higher
psql --version       # Should show PostgreSQL 12.x or higher okkm install weld kiyl blpn 
```

---

## Project Setup

### Step 1: Create Node.js Project Structure

```bash
# Navigate to your project directory
cd tech-portal

# Initialize Node.js project
npm init -y

# Install required dependencies
npm install express pg dotenv cors bcryptjs jsonwebtoken multer helmet express-rate-limit
npm install --save-dev nodemon

# Create directory structure
mkdir -p server/routes server/middleware server/controllers server/models server/config
mkdir -p migrations seeds logs uploads
```

### Step 2: Create .gitignore

Create `.gitignore` in the root directory:
```
node_modules/
.env
.env.local
logs/
uploads/
*.log
.DS_Store
dist/
build/
```

### Step 3: Update package.json

Add these scripts to `package.json`:
```json
{
  "scripts": {
    "start": "node server/index.js",
    "dev": "nodemon server/index.js",
    "migrate": "node migrations/run.js",
    "seed": "node seeds/run.js"
  }
}
```

---

## Database Migration

### Step 1: Create PostgreSQL Database

```bash
# Login to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE techstream_portal;

# Create user (optional, for security)
CREATE USER techstream_user WITH PASSWORD 'secure_password';
ALTER ROLE techstream_user WITH CREATEDB;
GRANT ALL PRIVILEGES ON DATABASE techstream_portal TO techstream_user;

# Exit psql
\q
```

### Step 2: Run Database Schema

Create `migrations/001_initial_schema.sql` with the PostgreSQL schema (see files below).

```bash
# Run migrations
psql -U postgres -d techstream_portal -f migrations/001_initial_schema.sql
```

### Step 3: Data Migration (if you have existing MySQL data)

#### Option A: Export from MySQL to PostgreSQL
```bash
# Export from MySQL
mysqldump -u root techstream_portal > backup.sql

# Convert MySQL dump to PostgreSQL format (manual or using tools)
# Common differences:
# - AUTO_INCREMENT → SERIAL
# - INT → INTEGER
# - VARCHAR → VARCHAR with size
# - ENUM → VARCHAR or custom type
# - TIMESTAMP → TIMESTAMP WITH TIME ZONE
```

#### Option B: Use Migration Scripts
Create `scripts/migrate-mysql-to-pg.js` to programmatically migrate data (provided in backend files).

---

## Backend Setup

### Step 1: Environment Configuration

Create `.env` file in root directory:
```env
# Server
NODE_ENV=development
PORT=3000
SERVER_URL=http://localhost:3000

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=techstream_portal
DB_USER=techstream_user
DB_PASSWORD=secure_password

# JWT
JWT_SECRET=your_super_secret_jwt_key_change_this
JWT_EXPIRE=7d

# Session
SESSION_SECRET=your_session_secret_key

# File Upload
UPLOAD_DIR=./uploads
MAX_FILE_SIZE=52428800  # 50MB in bytes

# CORS
CORS_ORIGIN=http://localhost:5500,http://localhost:3000

# Email (optional)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
```

### Step 2: Create Server Entry Point

Create `server/index.js` (provided in backend files).

### Step 3: Create Database Connection

Create `server/config/database.js` (provided in backend files).

### Step 4: Create Routes and Controllers

- `server/routes/auth.js` - Authentication routes
- `server/routes/resources.js` - Resource management routes
- `server/controllers/authController.js` - Auth logic
- `server/controllers/resourceController.js` - Resource logic
- `server/models/User.js` - User model
- `server/models/Resource.js` - Resource model

(See complete file structure below)

---

## Frontend Updates

### Step 1: Update API Base URL

In `js/app.js`, change:
```javascript
// OLD (PHP)
const API = 'api';

// NEW (Node.js)
const API = 'http://localhost:3000/api';
```

### Step 2: Update API Endpoints

All API calls should use the new format:
```javascript
// OLD
fetch(`${API}/auth.php?action=login`, {...})

// NEW
fetch(`${API}/auth/login`, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify(data)
})
```

### Step 3: Authentication with JWT

Update `checkAuth()` function:
```javascript
async function checkAuth() {
  try {
    const res = await fetch(`${API}/auth/check`, {
      headers: {
        'Authorization': `Bearer ${localStorage.getItem('token')}`
      }
    });
    const data = await res.json();
    if (data.success) {
      currentUser = data.user;
      updateAuthUI();
    }
  } catch (err) {
    console.error('Auth check failed:', err);
  }
}
```

### Step 4: Handle Login/Logout Tokens

Update login function to store JWT token:
```javascript
async function handleLogin(email, password) {
  const res = await fetch(`${API}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password })
  });
  
  const data = await res.json();
  if (data.success) {
    localStorage.setItem('token', data.token);
    currentUser = data.user;
    updateAuthUI();
  }
}
```

---

## Environment Configuration
## port ek depepends lokuwt hithnn ep 

### For Development
```bash
# Create .env.development
NODE_ENV=development
PORT=3000
DB_HOST=localhost
DB_USER=techstream_user
```

### For Production
```bash
# Create .env.production
NODE_ENV=production
PORT=80 (or use a process manager)
DB_HOST=your-production-db-host
```

---

## Running the Application

### Step 1: Start PostgreSQL
```bash
# Windows (if installed as service)
net start postgresql-x64-14

# macOS (Homebrew)
brew services start postgresql

# Linux
sudo service postgresql start
```

### Step 2: Run Database Migrations
```bash
npm run migrate
```

### Step 3: Seed Initial Data (optional)
```bash
npm run seed
```

### Step 4: Start Development Server
```bash
npm run dev
```

Server will be available at `http://localhost:3000`

### Step 5: Serve Frontend
Use Live Server or HTTP server for frontend files:
```bash
# Using Python (built-in)
python -m http.server 5500

# Using Node.js http-server
npm install -g http-server
http-server --port 5500
```

Access the application at `http://localhost:5500`

---

## API Endpoint Mapping

### Authentication
| Action | OLD | NEW |
|--------|-----|-----|
| Register | POST `/api/auth.php?action=register` | POST `/api/auth/register` |
| Login | POST `/api/auth.php?action=login` | POST `/api/auth/login` |
| Check Auth | GET `/api/auth.php?action=check` | GET `/api/auth/check` |
| Logout | POST `/api/auth.php?action=logout` | POST `/api/auth/logout` |

### Resources
| Action | OLD | NEW |
|--------|-----|-----|
| List | GET `/api/resources.php?action=list` | GET `/api/resources` |
| Show | GET `/api/resources.php?action=show&id=1` | GET `/api/resources/:id` |
| Create | POST `/api/resources.php?action=create` | POST `/api/resources` |
| Update | PUT `/api/resources.php?action=update&id=1` | PUT `/api/resources/:id` |
| Delete | DELETE `/api/resources.php?action=delete&id=1` | DELETE `/api/resources/:id` |

---

## Key Differences: PHP vs Node.js

| Feature | PHP | Node.js |
|---------|-----|---------|
| Sessions | `$_SESSION` | JWT tokens in localStorage |
| Database | PDO | pg (Node PostgreSQL driver) |
| Routing | URL query params | REST routes with params |
| Authentication | Sessions | JWT tokens |
| Async | Limited (basic callbacks) | Promises/async-await |
| File Upload | `$_FILES` | multer middleware |
| CORS | Manual headers | cors package |
| Validation | Manual checks | joi or express-validator |
| Error Handling | Try-catch, custom | Try-catch with middleware |

---

## Testing

### Backend Tests
```bash
npm install --save-dev jest supertest
npm test
```

### Manual Testing
1. Register a new user
2. Login with credentials
3. Upload a resource
4. Filter resources by subject
5. Add/remove favorites
6. Test logout

---

## Common Issues & Solutions

### Issue: Database Connection Failed
```
Solution: Check .env file, verify PostgreSQL is running, check credentials
psql -U techstream_user -d techstream_portal
```

### Issue: CORS Errors in Browser
```
Solution: Ensure CORS_ORIGIN in .env matches frontend URL
Check server/index.js has cors middleware configured correctly
```

### Issue: JWT Token Invalid
```
Solution: Verify JWT_SECRET is same on server
Check token format in Authorization header
Clear localStorage and re-login
```

### Issue: File Upload Fails
```
Solution: Verify uploads folder exists and has write permissions
Check MAX_FILE_SIZE in .env
Ensure multer middleware is configured
```

---

## Performance Optimization

### Database
```sql
-- Add indexes for common queries
CREATE INDEX idx_resources_subject ON resources(subject);
CREATE INDEX idx_resources_category ON resources(category);
CREATE INDEX idx_user_favorites_user ON user_favorites(user_id);
```

### Backend
```javascript
// Use connection pooling
const pool = new Pool({
  max: 20,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Cache frequently accessed data
const redis = require('redis');
const cacheClient = redis.createClient();
```

### Frontend
```javascript
// Implement pagination
// Lazy load resources
// Use service workers for offline support
```

---

## Deployment
## heroku ub klin pawicci krl tynwnm witrk krpn nttn ep session terminate wenw dn nthuw krnn giyoth 
### Using Heroku
```bash
# Install Heroku CLI
npm install -g heroku

# Login to Heroku
heroku login

# Create new app
heroku create your-app-name

# Add PostgreSQL addon
heroku addons:create heroku-postgresql:hobby-dev

# Deploy
git push heroku main

# View logs
heroku logs --tail
```

### Using Docker
```dockerfile
FROM node:16
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3000
CMD ["npm", "start"]
```

### Using PM2 (Production)
```bash
npm install -g pm2

# Start application
pm2 start server/index.js --name "techstream-api"

# Setup auto-restart on reboot
pm2 startup
pm2 save

# Monitor
pm2 monit
```

---

## Next Steps

1. ✅ Set up Node.js project structure
2. ✅ Create PostgreSQL database
3. ✅ Implement backend routes and controllers
4. ✅ Update frontend API calls
5. ✅ Test all endpoints
6. ✅ Configure environment variables
7. ✅ Deploy to production
8. ✅ Dekata namila pukata agill ghgnin 
---

## License
thope siyage license ek

---

**Migration Date:** 2026
**Updated:** May 12, 2026
harida puke amaruwa 