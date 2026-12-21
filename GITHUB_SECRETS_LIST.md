# GitHub Secrets Required for Auto-Deployment

## Add these secrets at:
**https://github.com/planeteyeai/CMS-Solar_App/settings/secrets/actions**

Click **"New repository secret"** for each one.

---

## 🔐 Required Secrets (9 total)

### 1. GOOGLE_PLAY_SERVICE_ACCOUNT_JSON
**What:** Service account JSON for Play Store uploads  
**How to get:**
1. Google Play Console → Setup → API access
2. Create service account: `github-actions-deploy`
3. Download JSON key file
4. Copy **entire file contents** and paste as secret value

**Example format:**
```json
{
  "type": "service_account",
  "project_id": "api-...",
  "private_key_id": "...",
  "private_key": "-----BEGIN PRIVATE KEY-----\n...",
  ...
}
```

---

### 2. KEYSTORE_BASE64
**What:** Your release signing keystore (base64 encoded)  
**Command to generate:**
```bash
base64 -w 0 /home/sid/SolarOps/CMS-Solar_App/android/app/cms-release-key.jks
```
**Copy the output and paste as secret value**

---

### 3. GOOGLE_SERVICES_JSON
**What:** Firebase configuration (base64 encoded)  
**Command to generate:**
```bash
base64 -w 0 /home/sid/SolarOps/CMS-Solar_App/android/app/google-services.json
```
**Copy the output and paste as secret value**

---

### 4. KEYSTORE_PASSWORD
**Value:** `Mitcon@123`

---

### 5. KEY_PASSWORD
**Value:** `Mitcon@123`

---

### 6. KEY_ALIAS
**Value:** `cms-release`

---

### 7. MIXPANEL_TOKEN
**What:** Your Mixpanel project token  
**How to get:**
1. Go to https://mixpanel.com
2. Select your SolarOps project
3. Settings → Project Settings
4. Copy "Project Token"

**Example:** `a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6`

---

### 8. FIREBASE_API_KEY_ANDROID
**Value:** `AIzaSyD5rkzhz1uIBrNMqM_Ve1QQdcpDFZO-S8E`

---

### 9. FIREBASE_APP_ID_ANDROID
**Value:** `1:497926973820:android:c1d3a65281451fdccb1cf9`

---

### 10. FIREBASE_MESSAGING_SENDER_ID
**Value:** `497926973820`

---

### 11. FIREBASE_PROJECT_ID
**Value:** `solarops-b03a4`

---

### 12. FIREBASE_STORAGE_BUCKET
**Value:** `solarops-b03a4.firebasestorage.app`

---

## ✅ Quick Commands to Get Values

Run these commands and copy the output:

```bash
# KEYSTORE_BASE64
base64 -w 0 /home/sid/SolarOps/CMS-Solar_App/android/app/cms-release-key.jks

# GOOGLE_SERVICES_JSON
base64 -w 0 /home/sid/SolarOps/CMS-Solar_App/android/app/google-services.json
```

---

## 🧪 After Adding Secrets - Test the Workflow

1. Go to https://github.com/planeteyeai/CMS-Solar_App/actions
2. Click "Build & Deploy to Google Play"
3. Click "Run workflow" button
4. Select "main" branch
5. Click "Run workflow"
6. Watch it build and deploy automatically!

---

## 🎯 What the Workflow Does

✅ Builds signed release AAB  
✅ Compiles secrets into binary (not in files)  
✅ Auto-increments build number  
✅ Uploads to Google Play Internal Testing track  
✅ Creates GitHub release for version tags  
✅ Stores AAB artifact for 30 days  

---

## 🔄 How Auto-Deployment Works

### Trigger 1: Push to main branch
```bash
git add .
git commit -m "New feature"
git push origin main
```
→ Automatically builds and deploys to Internal Testing

### Trigger 2: Create version tag
```bash
git tag v12.0.1
git push origin v12.0.1
```
→ Builds, deploys, AND creates GitHub release

### Trigger 3: Manual
→ Go to Actions tab → "Run workflow"

---

## 📊 Secrets Status Checklist

Before running workflow, verify you've added:

- [ ] GOOGLE_PLAY_SERVICE_ACCOUNT_JSON
- [ ] KEYSTORE_BASE64
- [ ] GOOGLE_SERVICES_JSON
- [ ] KEYSTORE_PASSWORD
- [ ] KEY_PASSWORD
- [ ] KEY_ALIAS
- [ ] MIXPANEL_TOKEN
- [ ] FIREBASE_API_KEY_ANDROID
- [ ] FIREBASE_APP_ID_ANDROID
- [ ] FIREBASE_MESSAGING_SENDER_ID
- [ ] FIREBASE_PROJECT_ID
- [ ] FIREBASE_STORAGE_BUCKET

---

## 🔒 Security Notes

✅ **Never commit these to Git:**
- android/app/cms-release-key.jks
- android/key.properties
- android/app/google-services.json
- Service account JSON file

✅ **GitHub Secrets are:**
- Encrypted at rest
- Never exposed in logs (shows ***)
- Only accessible during workflow runs
- Secure for CI/CD use

---

## 🆘 Troubleshooting

### "Service account not authorized"
→ Make sure you granted Play Console access to the service account

### "Package not found"
→ Verify package name is `com.cms.sitemanager` in workflow

### "Invalid keystore"
→ Regenerate KEYSTORE_BASE64 and update secret

### "Version code already exists"
→ Workflow uses github.run_number, should auto-increment

### Build fails
→ Check Actions logs for specific error
→ Verify all 12 secrets are added correctly

---

## 📞 Need Help?

See `AUTO_DEPLOYMENT_SETUP.md` for detailed step-by-step guide.
