# 🔧 Quick Fix Guide

## Problem 1: Port Already In Use

**Error**: `EADDRINUSE: address already in use :::3001`

### Solution:

```bash
# Stop the backend
./stop-backend.sh

# Or manually:
lsof -ti:3001 | xargs kill -9
```

---

## Problem 2: Environment Variables Not Loading

**Error**: `⚠️ Missing environment variables: CLOUDINARY_CLOUD_NAME...`

### Why This Happens:
- The `.env` file is in the project root
- The backend runs from `backend-api/` directory
- It was looking in the wrong place

### ✅ FIXED:
I've updated `backend-api/src/config.ts` to load from `../.env`

---

## 🚀 Quick Start (Clean Start)

### Option 1: Use the restart script
```bash
chmod +x restart-backend.sh
./restart-backend.sh
```

### Option 2: Manual steps
```bash
# Stop any existing backend
./stop-backend.sh

# Start backend
cd backend-api
npm run dev
```

---

## ✅ Verify It's Working

You should see:
```
✅ Cloudinary configured: dg7dh1h0o
✅ Claude AI configured
✅ Google Cloud Vision configured
✅ ListLift Backend API running on port 3001
```

**NOT** this:
```
⚠️  Missing environment variables: CLOUDINARY_CLOUD_NAME...
⚠️  Claude AI not configured...
⚠️  Google Cloud Vision not configured...
```

---

## 🧪 Test the APIs

### 1. Check Health
```bash
curl http://localhost:3001/health
```

Should return:
```json
{
  "status": "ok",
  "services": {
    "database": "connected",
    "storage": "configured",
    "ai": "configured"
  }
}
```

### 2. Check Usage Limits
```bash
curl http://localhost:3001/usage
```

Should return usage stats for all services.

### 3. Try Google Vision API
```bash
cd backend-api
node test-vision-api.js
```

Should show label detection results.

---

## 🔍 Still Having Issues?

### Check if .env is loading:
```bash
cd backend-api
node -e "require('dotenv').config({path:'../.env'}); console.log(process.env.CLOUDINARY_CLOUD_NAME)"
```

Should print: `dg7dh1h0o`

### Check if service account file exists:
```bash
ls -la ../gen-lang-client-0033145844-6380c7507701.json
```

Should show the file.

### Check if port is free:
```bash
lsof -i :3001
```

Should show nothing (empty output).

---

## 📝 Common Issues

### Issue: "Cannot find module"
**Solution**: 
```bash
cd backend-api
npm install
```

### Issue: "Permission denied"
**Solution**:
```bash
chmod +x stop-backend.sh
chmod +x restart-backend.sh
```

### Issue: Still seeing "Missing environment variables"
**Check**:
1. Is `.env` in the root directory? `ls ../.env`
2. Does it have the credentials? `cat ../.env | grep CLOUDINARY`
3. Try absolute path in config.ts if relative doesn't work

---

## ✅ All Good Now!

After fixing, you should see:
- ✅ Backend starts without errors
- ✅ All services configured
- ✅ No "Missing environment variables" warnings
- ✅ Port 3001 available and listening

**Ready to test!** 🎉
