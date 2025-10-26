# 🚨 Railway Configuration Fix Required

## Problem

Railway is failing to build because it can't find the `apps/` directory. The built assets in `public/` are already committed to git, but Railway's build script can't find them because of the **Root Directory** configuration.

## Solution

You need to configure Railway to use the **repository root** instead of just the `apps/web-rails` directory.

---

## 🔧 Fix in Railway Dashboard

### Step 1: Open Railway Project Settings

1. Go to https://railway.app/
2. Select your project
3. Click on the **web-rails** service

### Step 2: Update Service Settings

1. Click on **Settings** tab
2. Find **"Root Directory"** setting
3. **Delete or clear the Root Directory** setting (make it blank/empty)
   - If it currently says `apps/web-rails`, remove that
   - Leave it BLANK or set it to `.` (dot)

### Step 3: Update Watch Paths (Optional but Recommended)

Still in Settings, find "Watch Paths":
- Add these paths (one per line):
  ```
  apps/web-rails/**
  apps/admin-dashboard/**
  apps/tenant-dashboard/**
  apps/hosted-chat/**
  apps/landing-page/**
  apps/tenant-creation/**
  ```

This ensures Railway rebuilds when any frontend app changes.

### Step 4: Trigger Redeploy

1. Go to **Deployments** tab
2. Click **"Deploy"** or **"Redeploy"** button
3. Watch the build logs

---

## ✅ What Should Happen

With Root Directory blank, Railway will:
1. Clone the entire repository
2. Change to `apps/web-rails` for the build (Nixpacks auto-detects this)
3. Run `build-frontend.sh` which can now access `../apps/` directories
4. Build all frontend apps or use pre-committed assets

---

## 🔍 Verify It Works

After deploying, check the build logs for:
```
🚀 Building frontend applications for Railway deployment...
📁 Rails directory: /app/apps/web-rails
📁 Found apps directory at: /app/apps

📦 Building Admin Dashboard...
📦 Building Tenant Dashboard...
📦 Building Hosted Chat...
📦 Building Landing Page...
📦 Building Tenant Creation...
🎉 All frontend applications built and deployed successfully!
```

OR if using pre-committed assets:
```
📦 Railway environment detected - frontend apps not available
📦 Frontend assets should be pre-built and committed to Git  
📦 Checking if assets exist in public directory...
✅ Frontend assets found in public directory
✅ Skipping frontend build process
```

---

## 🎯 Alternative: Pre-Commit Assets (If Above Doesn't Work)

If Railway still can't access the apps directory, we can commit the built assets:

1. Locally run:
   ```bash
   cd apps/web-rails
   ./build-frontend.sh
   git add public/
   git commit -m "Add pre-built frontend assets for Railway"
   git push
   ```

2. Railway will then use the pre-committed assets and skip the build

---

## 📋 Current Railway Configuration

The `railway.json` expects to run from `apps/web-rails` with access to parent directories:

```json
{
  "build": {
    "builder": "NIXPACKS",
    "buildCommand": "bundle install && bundle exec rails assets:precompile && chmod +x ./build-frontend.sh && ./build-frontend.sh"
  }
}
```

The `build-frontend.sh` script tries to find apps in:
- `../apps` (parent directory) ✅ This will work if Root Directory is blank
- `apps` (current directory)
- `../../apps` (grandparent)

---

## 🚀 After Fix, Test These URLs

Once deployed successfully:

✅ `https://getaskaway.com/` - Landing page  
✅ `https://getaskaway.com/create-app` - Tenant creation  
✅ `https://admin.getaskaway.com/` - Admin dashboard  
✅ `https://thommysdaily-daily.getaskaway.com/` - Redirects to /ask  
✅ `https://thommysdaily-daily.getaskaway.com/ask` - Hosted chat  
✅ `https://thommysdaily-daily.getaskaway.com/manage` - Tenant dashboard  

---

**TL;DR**: Go to Railway dashboard → web-rails service → Settings → Clear/Delete "Root Directory" setting → Redeploy

