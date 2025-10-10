# Enable Required Google Cloud APIs

## 🎯 Required APIs for ListLift AI

You need to enable **ONE API**:

### 1. Cloud Vision API ✅ (Required)
**What it does**: Analyzes images for labels, objects, colors, and text

**Enable it here**: https://console.cloud.google.com/apis/library/vision.googleapis.com

---

## 🚀 Quick Enable Guide

### Option 1: Direct Link (Easiest)
1. Click: https://console.cloud.google.com/apis/library/vision.googleapis.com
2. Select your project: **listlift-ai**
3. Click the blue **"ENABLE"** button
4. Wait 10-30 seconds for activation
5. ✅ Done!

### Option 2: Via Google Cloud Console
1. Go to: https://console.cloud.google.com
2. Select project: **listlift-ai** (from dropdown at top)
3. Click hamburger menu (☰) → **APIs & Services** → **Library**
4. Search: **"Cloud Vision API"**
5. Click on it
6. Click **"ENABLE"**
7. ✅ Done!

### Option 3: Via Command Line (gcloud CLI)
```bash
# Make sure you're logged in and have the right project
gcloud config set project listlift-ai

# Enable the Vision API
gcloud services enable vision.googleapis.com

# Verify it's enabled
gcloud services list --enabled | grep vision
```

---

## ✅ Verify APIs Are Enabled

### Method 1: Test Script
```bash
cd backend-api
node test-vision-api.js
```

**Success looks like**:
```
✅ Google Cloud Vision API is working!
🏷️  LABEL DETECTION RESULTS:
   1. Product (95% confidence)
   ...
```

**Failure looks like**:
```
❌ API Error Response: {
  "error": {
    "code": 403,
    "message": "Cloud Vision API has not been used in project..."
  }
}
```

### Method 2: Check in Console
1. Go to: https://console.cloud.google.com/apis/dashboard
2. Select project: **listlift-ai**
3. Look for **"Cloud Vision API"** in the enabled APIs list
4. Should show **"Enabled"** with green checkmark ✅

### Method 3: Try a Test Request
```bash
# Replace with your API key
curl -X POST \
  "https://vision.googleapis.com/v1/images:annotate?key=YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "requests": [{
      "image": {"source": {"imageUri": "https://res.cloudinary.com/demo/image/upload/sample.jpg"}},
      "features": [{"type": "LABEL_DETECTION", "maxResults": 5}]
    }]
  }'
```

**If enabled**: Returns JSON with labels
**If not enabled**: Returns 403 error with "API not enabled" message

---

## 🔧 Troubleshooting

### Error: "Cloud Vision API has not been used in project"

**Cause**: API is not enabled

**Fix**:
1. Go to: https://console.cloud.google.com/apis/library/vision.googleapis.com
2. Make sure **listlift-ai** project is selected
3. Click **ENABLE**
4. Wait 30 seconds
5. Try again

### Error: "API key not valid"

**Cause**: Wrong project or restricted API key

**Fix**:
1. Go to: https://console.cloud.google.com/apis/credentials
2. Find your API key
3. Click "Edit"
4. Under "API restrictions":
   - Select **"Don't restrict key"** (for testing)
   - OR select **"Restrict key"** and choose **"Cloud Vision API"**
5. Save
6. Try again

### Error: "Request had invalid authentication credentials"

**Cause**: API key is missing or incorrect

**Fix**:
1. Check `.env` file has: `GOOGLE_CLOUD_API_KEY=your-actual-key`
2. No spaces around the `=`
3. No quotes around the key
4. Get key from: https://console.cloud.google.com/apis/credentials

### Error: "The caller does not have permission"

**Cause**: Wrong project selected or billing not enabled

**Fix**:
1. Make sure you're using project **listlift-ai**
2. Check billing is enabled: https://console.cloud.google.com/billing
3. Free tier doesn't require billing, but account must be verified

---

## 💰 Billing Setup (Optional but Recommended)

### Free Tier Doesn't Require Billing
- First 1,000 Vision API calls per month = **FREE**
- No credit card required for free tier

### But Setting Up Billing Is Good For:
- Going beyond free tier limits
- Accessing other Google Cloud services
- Getting higher rate limits

### Enable Billing (Optional)
1. Go to: https://console.cloud.google.com/billing
2. Link a billing account (or create one)
3. Select **listlift-ai** project
4. ✅ Set spending alerts at $5, $10, $20

---

## 📊 Current Project Setup

Based on your `.env` file:

```bash
GOOGLE_CLOUD_PROJECT_ID=listlift-ai
GOOGLE_CLOUD_API_KEY=680467ab5b0da677979a0d9bc06aec205014a509
```

### What You Need to Do:

1. ✅ **Project exists**: listlift-ai
2. ✅ **API key exists**: 680467ab5b...
3. ❓ **Cloud Vision API enabled?**: Check with test script

```bash
cd backend-api
node test-vision-api.js
```

If you see errors, enable the API:
👉 https://console.cloud.google.com/apis/library/vision.googleapis.com

---

## 🎯 Quick Checklist

- [ ] Cloud Vision API enabled
- [ ] API key is valid and unrestricted (or restricted to Vision API only)
- [ ] Project is **listlift-ai**
- [ ] Test script passes: `node test-vision-api.js`
- [ ] Backend logs show: "✅ Google Cloud Vision configured"

---

## 📞 Still Having Issues?

### Check These:

1. **Right Project?**
   ```bash
   # Your .env should have:
   GOOGLE_CLOUD_PROJECT_ID=listlift-ai
   ```

2. **API Enabled?**
   - Visit: https://console.cloud.google.com/apis/dashboard
   - Look for "Cloud Vision API" in enabled list

3. **Valid API Key?**
   - Visit: https://console.cloud.google.com/apis/credentials
   - Find your key: 680467ab5b0da677979a0d9bc06aec205014a509
   - Check it's not restricted or deleted

4. **Test It:**
   ```bash
   cd backend-api
   node test-vision-api.js
   ```

---

## 🎉 Once Enabled

You should see in backend logs:
```
✅ Google Cloud Vision configured
🔍 Using Google Cloud Vision API...
✅ Google Cloud Vision analysis complete: {
  labelsFound: 12,
  colorsFound: 5,
  textFound: 3
}
```

---

## 📚 Useful Links

- **Enable Cloud Vision API**: https://console.cloud.google.com/apis/library/vision.googleapis.com
- **API Dashboard**: https://console.cloud.google.com/apis/dashboard
- **Credentials**: https://console.cloud.google.com/apis/credentials
- **Billing**: https://console.cloud.google.com/billing
- **Vision API Docs**: https://cloud.google.com/vision/docs
- **Pricing**: https://cloud.google.com/vision/pricing

---

**Summary**: Just enable the Cloud Vision API at the link above, then run the test script to verify! 🚀
