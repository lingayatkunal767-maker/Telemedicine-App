# Aiven Cloud PostgreSQL Setup Guide

This guide will help you set up and connect your Telemedicine App backend to Aiven Cloud PostgreSQL.

## 📋 Prerequisites
- Node.js (v16 or higher) installed
- npm package manager
- Git (for cloning/managing the project)

## 🚀 Setting Up Aiven PostgreSQL

### Step 1: Create Aiven Account
1. Go to [https://aiven.io/](https://aiven.io/)
2. Click "Sign Up" (or "Start Free Trial")
3. Create your account with email/Google/GitHub
4. Verify your email address

### Step 2: Create PostgreSQL Service
1. After logging in, click **"Create Service"**
2. Select **"PostgreSQL"**
3. Choose **"Free Plan"** (or your preferred plan)
   - Free tier includes: 1 CPU, 1GB RAM, 5GB storage (sufficient for development!)
4. Select cloud provider: **AWS**, **Google Cloud**, or **Azure**
5. Choose region closest to you (e.g., `aws-us-east-1`)
6. Give your service a name: `upchar-sathi-db`
7. Click **"Create Service"**
8. ⏳ Wait 5-10 minutes for the service to start (status will change from "Rebuilding" to "Running")

### Step 3: Get Connection Details
1. Once the service is **Running**, click on it
2. Go to the **"Overview"** tab
3. You'll see connection information:
   - **Host**: `your-service-name.aivencloud.com`
   - **Port**: `25060` (default)
   - **Username**: `avnadmin`
   - **Password**: [shown in the interface]
   - **Database**: `defaultdb`
   - **SSL Mode**: `require`

### Step 4: Copy Connection String
Aiven provides a ready-to-use connection string. Look for **"PostgreSQL URI"**:

```
postgres://avnadmin:password@your-service.aivencloud.com:25060/defaultdb?sslmode=require
```

## 🔧 Configuring Your Backend

### Step 1: Update .env File
Navigate to your backend folder and edit the `.env` file:

```bash
c:\Users\Admin\Desktop\New folder\Telemedicine-App-backup\backend\.env
```

Replace the `DATABASE_URL` with your Aiven connection string:

```env
# PostgreSQL Database (Aiven Cloud)
DATABASE_URL="postgres://avnadmin:YOUR_PASSWORD@your-service-name.aivencloud.com:25060/defaultdb?sslmode=require"

# JWT Configuration
JWT_SECRET=your_super_secret_jwt_key_here_change_this_in_production
JWT_EXPIRE=7d

# Sarvam AI API Key
SARVAM_API_KEY=sk_xn5ywsjt_EbDUqI29oqIB2khvpeKNilqD

# Server Configuration
PORT=5000
NODE_ENV=development
FRONTEND_URL=http://localhost:3000
```

**IMPORTANT**: 
- Replace `YOUR_PASSWORD` with the actual password from Aiven
- Replace `your-service-name` with your actual service name
- Keep `?sslmode=require` at the end (Aiven requires SSL)

### Step 2: Install Dependencies
```bash
cd "C:\Users\Admin\Desktop\New folder\Telemedicine-App-backup\backend"
npm install
```

This will install:
- `@prisma/client` (Prisma ORM client)
- `prisma` (Prisma CLI)
- All other backend dependencies

### Step 3: Generate Prisma Client
```bash
npx prisma generate
```

This creates the Prisma Client based on your schema.

### Step 4: Run Database Migrations
```bash
npx prisma migrate dev --name init
```

This command:
1. Creates all tables in your Aiven PostgreSQL database
2. Applies the schema from `prisma/schema.prisma`
3. Generates migration files

You should see:
```
✓ Initialized Prisma Client
✓ Generated Prisma Client
The following migration(s) have been created:
  20240101000000_init

✓ Your database is now in sync with your schema.
```

### Step 5: (Optional) Seed Test Data
You can use Prisma Studio to add test data:

```bash
npx prisma studio
```

This opens a web interface at http://localhost:5555 where you can:
- View all tables
- Add sample doctors, medicines, etc.
- Test queries

### Step 6: Start the Backend Server
```bash
npm run dev
```

You should see:
```
Server running on port 5000
✓ PostgreSQL Connected via Prisma
```

## 🧪 Testing the Connection

### Test 1: Health Check
```bash
curl http://localhost:5000/health
```

Expected response:
```json
{
  "status": "ok",
  "timestamp": "2025-06-28T12:34:56.789Z",
  "uptime": 123.456
}
```

### Test 2: Register a User
```bash
Invoke-WebRequest -Uri "http://localhost:5000/api/auth/register" -Method POST -ContentType "application/json" -Body '{
  "email": "test@example.com",
  "password": "Test@1234",
  "fullName": "Test User",
  "mobile": "1234567890",
  "role": "PATIENT",
  "language": "ENGLISH"
}'
```

You should get a success response with a JWT token!

## 📊 Managing Your Database

### View Tables in Aiven Console
1. Go to your Aiven PostgreSQL service
2. Click **"Tables"** tab
3. You should see:
   - `User` (users table)
   - `Doctor` (doctor profiles)
   - `Appointment` (appointments)
   - `Medicine` (medicines)
   - `_prisma_migrations` (migration history)

### View Data with Prisma Studio
```bash
npx prisma studio
```

### Run Queries Directly
In Aiven console, go to **"Query Editor"** tab:

```sql
-- Count total users
SELECT COUNT(*) FROM "User";

-- Get all doctors with their user info
SELECT u."fullName", d."specialization", d."city" 
FROM "Doctor" d 
JOIN "User" u ON d."userId" = u.id;

-- Get recent appointments
SELECT * FROM "Appointment" ORDER BY "createdAt" DESC LIMIT 10;
```

## 🔒 Security Checklist

✅ **SSL is enabled** (Aiven enforces SSL by default)  
✅ **Password is not committed** (keep `.env` in `.gitignore`)  
✅ **JWT_SECRET is unique** (change the default value)  
✅ **Firewall rules configured** (Aiven allows connections from any IP by default; restrict if needed)  
✅ **Connection pooling** (Prisma handles this automatically)  

## 📝 Common Commands Reference

```bash
# Install dependencies
npm install

# Generate Prisma Client
npx prisma generate

# Create migration
npx prisma migrate dev --name migration_name

# Apply migrations to production
npx prisma migrate deploy

# Reset database (CAUTION: deletes all data)
npx prisma migrate reset

# Open Prisma Studio
npx prisma studio

# Start development server
npm run dev

# Start production server
npm start
```

## 🐛 Troubleshooting

### Error: "Can't reach database server"
**Solution**: 
- Check if your Aiven service status is "Running"
- Verify DATABASE_URL is correct
- Ensure `?sslmode=require` is at the end

### Error: "SSL connection required"
**Solution**: 
- Add `?sslmode=require` to your DATABASE_URL
- Example: `postgres://user:pass@host:25060/db?sslmode=require`

### Error: "Authentication failed"
**Solution**: 
- Double-check username and password from Aiven console
- Password may contain special characters - enclose in quotes if needed
- Example: `postgres://avnadmin:'p@ss word'@host:25060/db`

### Error: "Prisma Client not initialized"
**Solution**: 
```bash
npx prisma generate
```

### Error: "Table does not exist"
**Solution**: 
```bash
npx prisma migrate dev --name init
```

### Slow queries/connection timeouts
**Solution**: 
- Check if you're on free tier (limited resources)
- Add connection pooling parameters:
  ```
  DATABASE_URL="postgres://...?sslmode=require&connection_limit=10&pool_timeout=30"
  ```

## 📚 Additional Resources

- [Prisma Documentation](https://www.prisma.io/docs/)
- [Aiven PostgreSQL Documentation](https://aiven.io/docs/products/postgresql)
- [PostgreSQL Tutorial](https://www.postgresql.org/docs/current/tutorial.html)
- [Prisma Schema Reference](https://www.prisma.io/docs/reference/api-reference/prisma-schema-reference)

## 🎉 Next Steps

After successful setup:
1. ✅ Create sample doctors via Prisma Studio
2. ✅ Add test medicines
3. ✅ Test appointment booking from Flutter app
4. ✅ Configure Flutter app to connect to backend:
   - Update `baseUrl` in `lib/services/api_service.dart`
   - Change from `http://10.0.2.2:5000/api` to your actual backend URL
5. ✅ Deploy backend to production (Render, Railway, Heroku, etc.)

---

**Need help?** Check the error logs in your terminal or Aiven service logs in the web console.
