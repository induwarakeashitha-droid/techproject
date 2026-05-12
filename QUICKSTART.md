# 🚀 Quick Start Guide - TechStream Portal (Node.js + PostgreSQL)

## Prerequisites
- Node.js 16+ 
- PostgreSQL 12+
- npm or yarn
- Git (optional)

## ⚡ Quick Setup (5 minutes)

### Step 1: Install Dependencies
```bash
cd tech-portal
npm install
```

### Step 2: Configure Environment
```bash
# Copy example to .env
cp .env.example .env

# Edit .env with your database credentials
# nano .env (or use your editor)

# Minimum required settings:
DB_HOST=localhost
DB_PORT=5432
DB_NAME=techstream_portal
DB_USER=postgres
DB_PASSWORD=your_password
JWT_SECRET=your_secret_key_here
```

### Step 3: Create PostgreSQL Database
```bash
# Login to PostgreSQL
psql -U postgres

# Run these commands:
CREATE DATABASE techstream_portal;
CREATE USER techstream_user WITH PASSWORD 'secure_password';
ALTER ROLE techstream_user WITH CREATEDB;
GRANT ALL PRIVILEGES ON DATABASE techstream_portal TO techstream_user;
\q
```

### Step 4: Run Database Migrations
```bash
npm run migrate
```

### Step 5: Seed Initial Data (Optional)
```bash
npm run seed
```

### Step 6: Start the Server
```bash
# Development mode (with auto-reload)
npm run dev

# Production mode
npm start
```

Server runs at: `http://localhost:3000`

### Step 7: Open Frontend
```bash
# In another terminal, serve the frontend
cd tech-portal
python -m http.server 5500
# or using Node.js:
npx http-server --port 5500
```

Frontend opens at: `http://localhost:5500`

---

## 📝 Important Configuration

### 1. Update Frontend API URL
Edit `js/app.js` line 9:
```javascript
// Change from:
const API = 'api';

// To:
const API = 'http://localhost:3000/api';
```

### 2. Test Credentials (after seeding)
- **Admin**: admin@techstream.com / admin123
- **User**: testuser@example.com / user123

---

## 🔧 Common Issues & Solutions

### Issue: Database connection failed
```
Error: connect ECONNREFUSED 127.0.0.1:5432
```
**Solution:**
- Start PostgreSQL service
- Verify credentials in .env
- Check database exists: `psql -l`

### Issue: JWT errors on login
```
Error: Cannot find module 'jsonwebtoken'
```
**Solution:**
```bash
npm install jsonwebtoken
```

### Issue: CORS errors in browser console
```
Cross-Origin Request Blocked
```
**Solution:**
- Add your frontend URL to CORS_ORIGIN in .env
- Example: `CORS_ORIGIN=http://localhost:5500`

### Issue: File uploads not working
```bash
# Ensure uploads directory exists
mkdir -p server/uploads
# Or the root uploads directory
mkdir -p uploads
```

### Issue: Port already in use
```bash
# Windows - find and kill process on port 3000
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# macOS/Linux
lsof -i :3000
kill -9 <PID>
```

---

## 🌐 API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `POST /api/auth/logout` - Logout
- `GET /api/auth/check` - Check authentication
- `GET /api/auth/profile` - Get user profile
- `PUT /api/auth/profile` - Update profile
- `POST /api/auth/change-password` - Change password

### Resources
- `GET /api/resources` - List all resources
- `GET /api/resources/:id` - Get resource details
- `POST /api/resources` - Create resource (requires auth + file)
- `PUT /api/resources/:id` - Update resource
- `DELETE /api/resources/:id` - Delete resource
- `GET /api/resources/featured` - Get featured resources
- `GET /api/resources/stats` - Get statistics

### Favorites
- `POST /api/resources/:id/favorite` - Add to favorites
- `DELETE /api/resources/:id/favorite` - Remove from favorites
- `GET /api/resources/user/favorites` - Get user favorites

---

## 📊 Project Structure
```
tech-portal/
├── server/
│   ├── config/
│   │   ├── database.js      # Database connection
│   │   └── middleware.js    # Express middleware
│   ├── middleware/
│   │   ├── auth.js          # JWT verification
│   │   └── validators.js    # Input validation
│   ├── models/
│   │   ├── User.js          # User model
│   │   └── Resource.js      # Resource model
│   ├── controllers/
│   │   ├── authController.js
│   │   └── resourceController.js
│   ├── routes/
│   │   ├── auth.js
│   │   └── resources.js
│   └── index.js             # Server entry point
├── migrations/
│   ├── 001_initial_schema.sql
│   └── run.js               # Migration runner
├── seeds/
│   └── run.js               # Database seeding
├── uploads/                 # User file uploads
├── js/                      # Frontend scripts
├── css/                     # Styles
├── index.html, login.html, etc.
├── package.json
├── .env.example
└── MIGRATION_GUIDE.md       # Detailed guide
```

---

## 🧪 Testing the API

### Using cURL
```bash
# Register
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"password123"}'

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"identifier":"test@example.com","password":"password123"}'

# Get resources
curl http://localhost:3000/api/resources
```

### Using Postman
1. Open Postman
2. Create new requests for each endpoint
3. Set Authorization header: `Bearer {token}`
4. Test endpoints

---

## 📦 Deployment

### Heroku
```bash
heroku create your-app-name
heroku addons:create heroku-postgresql:hobby-dev
git push heroku main
heroku run npm run migrate
heroku run npm run seed
```

### DigitalOcean / AWS / Other VPS
```bash
# Setup Node.js and PostgreSQL on server
# Push code to server
# Install dependencies
npm install

# Run migrations
npm run migrate

# Start with PM2 (recommended)
npm install -g pm2
pm2 start server/index.js --name techstream
pm2 startup
pm2 save
```

---

## 🛡️ Security Best Practices

1. **Never commit .env file** - Keep secrets safe
2. **Use strong JWT_SECRET** - At least 32 characters
3. **Enable HTTPS** - In production, always use HTTPS
4. **Validate all inputs** - Done via middleware validators
5. **Use environment variables** - For sensitive data
6. **Keep dependencies updated** - Run `npm audit` regularly
7. **Add rate limiting** - Already configured for /api routes
8. **Use helmet for HTTP headers** - Already configured

---

## 📚 Resources

- [Express.js Docs](https://expressjs.com/)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)
- [JWT Auth Guide](https://jwt.io/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)

---

## ❓ Getting Help

1. Check **MIGRATION_GUIDE.md** for detailed steps
2. Check **FRONTEND_API_UPDATES.md** for frontend changes
3. Review error messages in terminal/browser console
4. Check database logs: `sudo tail -f /var/log/postgresql/`

---

## ✅ Checklist

- [ ] Node.js and PostgreSQL installed
- [ ] Dependencies installed (`npm install`)
- [ ] `.env` file created and configured
- [ ] PostgreSQL database created
- [ ] Migrations ran (`npm run migrate`)
- [ ] Seed data loaded (`npm run seed`)
- [ ] Backend running (`npm run dev`)
- [ ] Frontend served on port 5500
- [ ] API URLs updated in `js/app.js`
- [ ] Login works with test credentials
- [ ] Resources load and display
- [ ] Favorites work (when logged in)

---

**🎉 Ready to go! Happy coding!**

For detailed documentation, see **MIGRATION_GUIDE.md**
