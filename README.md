# 📚 README - TechStream Portal Migration

## 🎯 Project Overview

This is a complete migration guide for converting **TechStream Portal** from **PHP/MySQL** to **Node.js/PostgreSQL** architecture. The project is a web-based educational resource portal for Advanced Level (A/L) students to browse, upload, and manage study materials.

---

## 📋 What's Included

### Documentation Files
| File | Purpose |
|------|---------|
| **QUICKSTART.md** | ⚡ 5-minute setup guide (start here!) |
| **MIGRATION_GUIDE.md** | 📖 Detailed step-by-step migration guide |
| **FRONTEND_API_UPDATES.md** | 🔄 Frontend changes required |
| **README.md** | 📚 This file |

### Backend Files (Node.js + Express)
| Path | Purpose |
|------|---------|
| `server/index.js` | Express server entry point |
| `server/config/` | Database & middleware configuration |
| `server/middleware/` | Authentication & validation |
| `server/models/` | User & Resource data models |
| `server/controllers/` | Business logic controllers |
| `server/routes/` | API endpoint definitions |

### Database Files (PostgreSQL)
| Path | Purpose |
|------|---------|
| `migrations/001_initial_schema.sql` | Database schema |
| `migrations/run.js` | Migration runner script |
| `seeds/run.js` | Database seeding script |

### Configuration Files
| File | Purpose |
|------|---------|
| `.env.example` | Environment variables template |
| `package.json` | Node.js dependencies |
| `.gitignore` | Git ignore rules |

---

## 🚀 Getting Started (Choose One)

### Option A: **Fastest Start** (Recommended)
1. Read [QUICKSTART.md](QUICKSTART.md) - 5 minutes
2. Follow the Quick Setup steps
3. Test the application

### Option B: **Complete Understanding**
1. Read [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) - 20 minutes
2. Understand architectural changes
3. Follow detailed setup
4. Review [FRONTEND_API_UPDATES.md](FRONTEND_API_UPDATES.md)

### Option C: **Step-by-Step Learning**
1. Read this README - 10 minutes
2. Review project structure
3. Understand key differences
4. Follow QUICKSTART or MIGRATION_GUIDE

---

## 🔄 Key Differences: PHP vs Node.js

| Aspect | PHP | Node.js |
|--------|-----|---------|
| **Framework** | Custom (procedural) | Express.js |
| **Database** | MySQL | PostgreSQL |
| **Sessions** | PHP Sessions ($_SESSION) | JWT Tokens (localStorage) |
| **Authentication** | Session-based | Token-based (JWT) |
| **API Routing** | Query parameters | RESTful routes + params |
| **Async Operations** | Limited | Promises/async-await |
| **File Upload** | $_FILES + move_uploaded_file | multer middleware |
| **CORS** | Manual headers | cors package |
| **Validation** | Manual checks | express-validator |
| **Error Handling** | Try-catch, custom | Middleware + Error handlers |

---

## 📊 Architecture Comparison

### Old Architecture (PHP)
```
User Browser
    ↓
HTML (index.html, etc)
    ↓
JS (app.js)
    ↓
PHP API (api/auth.php, api/resources.php)
    ↓
MySQL Database
```

### New Architecture (Node.js)
```
User Browser
    ↓
HTML (index.html, etc)
    ↓
JS (app.js) - with JWT in localStorage
    ↓
Express.js API (RESTful routes)
    ↓
PostgreSQL Database
```

---

## 🎯 Migration Path

1. **Database Phase**
   - Create PostgreSQL database
   - Run migrations (schema creation)
   - Run seeds (sample data)
   - Verify data integrity

2. **Backend Phase**
   - Set up Node.js/Express server
   - Create models and controllers
   - Define API routes
   - Test endpoints with Postman/cURL

3. **Frontend Phase**
   - Update API base URL
   - Change authentication to JWT
   - Update API calls to new endpoints
   - Test all features

4. **Testing Phase**
   - Manual testing
   - API endpoint testing
   - Integration testing
   - Performance testing

5. **Deployment Phase**
   - Configure production environment
   - Deploy backend
   - Deploy frontend
   - Monitor and maintain

---

## 📂 Project Structure Explained

```
tech-portal/
│
├── 📁 server/                          # Backend (Node.js)
│   ├── config/
│   │   ├── database.js                # PostgreSQL connection pool
│   │   └── middleware.js              # CORS, rate limiting, etc
│   ├── middleware/
│   │   ├── auth.js                    # JWT verification
│   │   └── validators.js              # Input validation
│   ├── models/
│   │   ├── User.js                    # User database operations
│   │   └── Resource.js                # Resource database operations
│   ├── controllers/
│   │   ├── authController.js          # Auth business logic
│   │   └── resourceController.js      # Resource business logic
│   ├── routes/
│   │   ├── auth.js                    # Auth endpoints
│   │   └── resources.js               # Resource endpoints
│   └── index.js                       # Server initialization
│
├── 📁 migrations/                      # Database schema
│   ├── 001_initial_schema.sql         # Create tables, indexes, functions
│   └── run.js                         # Migration runner
│
├── 📁 seeds/                           # Database seeding
│   └── run.js                         # Seed data generator
│
├── 📁 uploads/                         # User uploaded files
│   └── .gitkeep
│
├── 📁 js/                              # Frontend JavaScript
│   ├── app.js                         # Main app logic (needs updating)
│   └── canvas-bg.js                   # Background animation
│
├── 📁 css/                             # Frontend styles
│   └── style.css                      # Main stylesheet
│
├── 📄 index.html                       # Home page
├── 📄 login.html                       # Login page
├── 📄 dashboard.html                   # Dashboard page
├── 📄 browse.html                      # Browse resources page
│
├── 📄 package.json                     # Node.js dependencies
├── 📄 .env.example                     # Environment template
├── 📄 .gitignore                       # Git ignore rules
│
├── 📖 QUICKSTART.md                    # 5-minute setup
├── 📖 MIGRATION_GUIDE.md               # Detailed guide
├── 📖 FRONTEND_API_UPDATES.md          # Frontend changes
└── 📖 README.md                        # This file
```

---

## 🔌 API Endpoint Summary

### Authentication Endpoints
```
POST   /api/auth/register              Register new user
POST   /api/auth/login                 Login user
POST   /api/auth/logout                Logout user
GET    /api/auth/check                 Check authentication
GET    /api/auth/profile               Get user profile
PUT    /api/auth/profile               Update profile
POST   /api/auth/change-password       Change password
```

### Resource Endpoints
```
GET    /api/resources                  List resources (with filters)
GET    /api/resources/:id              Get resource details
POST   /api/resources                  Create resource
PUT    /api/resources/:id              Update resource
DELETE /api/resources/:id              Delete resource
GET    /api/resources/featured         Get featured resources
GET    /api/resources/stats            Get statistics
```

### Favorites Endpoints
```
POST   /api/resources/:id/favorite     Add to favorites
DELETE /api/resources/:id/favorite     Remove from favorites
GET    /api/resources/user/favorites   Get user favorites
```

---

## 🛠️ Technology Stack

### Backend
- **Runtime**: Node.js 16+
- **Framework**: Express.js 4.x
- **Database**: PostgreSQL 12+
- **Authentication**: JWT (jsonwebtoken)
- **Password Hashing**: bcryptjs
- **File Upload**: multer
- **Validation**: express-validator
- **Security**: helmet, cors
- **Rate Limiting**: express-rate-limit

### Frontend
- **HTML5**
- **CSS3** (with CSS Variables)
- **Vanilla JavaScript** (ES6+)
- **Fetch API** for HTTP requests

### DevOps
- **Version Control**: Git
- **Process Manager**: PM2 (production)
- **Environment**: dotenv
- **Package Manager**: npm

---

## 📝 Environment Variables

### Required (Database)
```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=techstream_portal
DB_USER=techstream_user
DB_PASSWORD=secure_password
```

### Required (Security)
```env
JWT_SECRET=your_super_secret_key_min_32_chars
SESSION_SECRET=your_session_secret_key
```

### Optional (Server)
```env
NODE_ENV=development
PORT=3000
SERVER_URL=http://localhost:3000
CORS_ORIGIN=http://localhost:5500
```

See `.env.example` for complete list.

---

## 🧪 Testing Guide

### Backend API Testing
```bash
# Test registration
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'

# Test login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "identifier": "test@example.com",
    "password": "password123"
  }'
```

### Frontend Testing
1. Open `http://localhost:5500` in browser
2. Test login/registration
3. Browse resources
4. Add/remove favorites
5. Upload resource (if admin)

---

## 🚀 Deployment Options

### Development
```bash
npm run dev
```

### Production (Node.js)
```bash
npm run migrate
npm run seed
NODE_ENV=production npm start
```

### Using PM2
```bash
pm2 start server/index.js --name "techstream"
pm2 startup
pm2 save
```

### Docker
```dockerfile
FROM node:16
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 3000
CMD ["npm", "start"]
```

### Cloud Platforms
- **Heroku**: Railway, Render
- **VPS**: DigitalOcean, Linode, AWS EC2
- **Serverless**: AWS Lambda, Azure Functions

---

## 🐛 Troubleshooting

### Server Won't Start
```
Error: listen EADDRINUSE: address already in use :::3000

→ Change PORT in .env or kill process on port 3000
```

### Database Connection Failed
```
Error: connect ECONNREFUSED 127.0.0.1:5432

→ Ensure PostgreSQL is running and credentials are correct
```

### JWT Errors
```
Error: Invalid token

→ Check JWT_SECRET in .env matches across all uses
→ Token format must be "Bearer {token}"
```

### CORS Errors
```
Cross-Origin Request Blocked

→ Add frontend URL to CORS_ORIGIN in .env
```

More troubleshooting in [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md)

---

## 📚 Learning Resources

- [Express.js Official Docs](https://expressjs.com/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [JWT Introduction](https://jwt.io/introduction)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)
- [REST API Design Guide](https://restfulapi.net/)
- [JavaScript Fetch API](https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API)

---

## 📞 Support

### For Questions About:
- **Setup**: See [QUICKSTART.md](QUICKSTART.md)
- **Migration Details**: See [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md)
- **Frontend Changes**: See [FRONTEND_API_UPDATES.md](FRONTEND_API_UPDATES.md)
- **API Routes**: Check `server/routes/` files
- **Database**: Check `migrations/` and `seeds/` files

---

## 📜 License

Same as original project

---

## ✅ Checklist Before Going Live

- [ ] All migrations run successfully
- [ ] Seed data loaded
- [ ] All API endpoints tested
- [ ] Frontend API URLs updated
- [ ] Environment variables configured
- [ ] JWT_SECRET is strong (32+ chars)
- [ ] CORS configured correctly
- [ ] Error logging enabled
- [ ] Rate limiting configured
- [ ] Helmet security headers enabled
- [ ] Database backups configured
- [ ] Monitoring/alerting set up

---

## 🎉 You're All Set!

Start with [QUICKSTART.md](QUICKSTART.md) to get running in 5 minutes, or dive into [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) for detailed explanations.

**Happy coding! 🚀**

---

*Last Updated: May 12, 2026*  
*Version: 2.0.0 (Node.js Edition)*
