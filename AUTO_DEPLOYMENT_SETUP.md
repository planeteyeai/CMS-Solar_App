# Auto-Deployment Setup Guide

This guide will help you set up automatic deployment to Google Play Store using GitHub Actions.

## Prerequisites

✅ App successfully deployed to Closed Testing manually  
✅ GitHub repository: https://github.com/planeteyeai/CMS-Solar_App  
✅ Google Play Console account with SolarOps app created  

---

## Step 1: Create Google Play Service Account

### A. Enable Google Play Android Developer API

1. Go to [Google Play Console](https://play.google.com/console)
2. Click **Setup** → **API access** (left sidebar)
3. If you see "API access not enabled":
   - Click **Link** to link to Google Cloud project
   - Or click **Create new project**

### B. Create Service Account

1. In **API access** page, scroll down to **Service accounts**
2. Click **Create new service account**
3. You'll be redirected to Google Cloud Console
4. Click **+ CREATE SERVICE ACCOUNT**
5. Fill in:
   - **Service account name:** `github-actions-deploy`
   - **Service account ID:** (auto-filled) `github-actions-deploy`
   - **Description:** `Used by GitHub Actions to auto-deploy to Play Store`
6. Click **CREATE AND CONTINUE**
7. **Grant this service account access to project:**
   - Role: Select **Service Account User**
   - Click **CONTINUE**
8. Click **DONE** (skip granting users access)

### C. Create JSON Key

1. Find your new service account in the list
2. Click on the service account email
3. Go to **KEYS** tab
4. Click **ADD KEY** → **Create new key**
5. Choose **JSON** format
6. Click **CREATE**
7. **Save the downloaded JSON file securely** (you'll need it for GitHub secrets)

### D. Grant Play Console Access

1. Go back to [Google Play Console](https://play.google.com/console) → **API access**
2. Find your service account (`github-actions-deploy@...`) in the list
3. Click **Grant access** (or **Manage Play Console permissions** if already linked)
4. Under **App permissions**:
   - Click **Add app**
   - Select **SolarOps**
   - Click **APPLY**
5. Under **Account permissions**, scroll to **Releases** section and enable:
   - ☑ **View app information and download bulk reports** (read-only)
   - ☑ **Manage production releases**
   - ☑ **Manage testing track releases**
6. Click **INVITE USER** → **SEND INVITATION**

---

## Step 2: Prepare Secrets

### A. Get Base64 Encoded Files

Run these commands in your terminal:

```bash
# 1. Keystore (base64)
base64 -w 0 /home/sid/SolarOps/CMS-Solar_App/android/app/cms-release-key.jks > keystore_base64.txt

# 2. Google Services JSON (base64)
base64 -w 0 /home/sid/SolarOps/CMS-Solar_App/android/app/google-services.json > google_services_base64.txt

# View the files
cat keystore_base64.txt
cat google_services_base64.txt
```

### B. Get Mixpanel Token

1. Go to [Mixpanel Dashboard](https://mixpanel.com)
2. Select your **SolarOps** project
3. Click **Settings** (gear icon) → **Project Settings**
4. Copy your **Project Token**

---

## Step 3: Add GitHub Secrets

Go to: https://github.com/planeteyeai/CMS-Solar_App/settings/secrets/actions

Click **"New repository secret"** for each of these:

| Secret Name | Value | Where to Get It |
|------------|-------|-----------------|
| `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Entire contents of the JSON file you downloaded in Step 1C | Open the JSON file and copy everything |
| `KEYSTORE_BASE64` | Contents of `keystore_base64.txt` | From Step 2A command output |
| `KEYSTORE_PASSWORD` | `Mitcon@123` | Your keystore password |
| `KEY_ALIAS` | `cms-release` | Your key alias |
| `KEY_PASSWORD` | `Mitcon@123` | Your key password |
| `GOOGLE_SERVICES_JSON` | Contents of `google_services_base64.txt` | From Step 2A command output |
| `MIXPANEL_TOKEN` | Your Mixpanel project token | From Step 2B |
| `FIREBASE_API_KEY_ANDROID` | `AIzaSyD5rkzhz1uIBrNMqM_Ve1QQdcpDFZO-S8E` | Already set |
| `FIREBASE_APP_ID_ANDROID` | `1:497926973820:android:c1d3a65281451fdccb1cf9` | Already set |
| `FIREBASE_MESSAGING_SENDER_ID` | `497926973820` | Already set |
| `FIREBASE_PROJECT_ID` | `solarops-b03a4` | Already set |
| `FIREBASE_STORAGE_BUCKET` | `solarops-b03a4.firebasestorage.app` | Already set |

---

## Step 4: Test the Workflow

### Option A: Manual Trigger (Recommended for first test)

1. Go to: https://github.com/planeteyeai/CMS-Solar_App/actions
2. Click on **"Build & Deploy to Google Play"** workflow
3. Click **"Run workflow"** dropdown
4. Select branch: `main`
5. Click **"Run workflow"**
6. Watch the workflow run in real-time
7. Check Google Play Console → Testing → Internal testing for the new release

### Option B: Automatic Trigger (Push to main)

The workflow will automatically run when you:
- Push commits to `main` branch
- Create a tag starting with `v` (e.g., `v1.0.0`)

```bash
# Commit and push
git add .
git commit -m "Setup auto-deployment"
git push origin main

# Or create a release tag
git tag v12.0.0
git push origin v12.0.0
```

---

## Step 5: Verify Deployment

### A. Check GitHub Actions

1. Go to: https://github.com/planeteyeai/CMS-Solar_App/actions
2. Find your workflow run
3. Verify all steps completed successfully ✅
4. Download the AAB artifact if needed

### B. Check Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Navigate to **SolarOps** app
3. Go to **Testing → Internal testing** (or **Closed testing**)
4. Verify the new version appears with the correct version code

---

## Workflow Behavior

### Triggers

- **Push to `main`**: Builds and deploys to Internal Testing track
- **Manual trigger**: Build and deploy on-demand from Actions tab
- **Tag push (`v*`)**: Build, deploy, and create GitHub release

### Tracks

- **Internal testing**: For quick team testing (20-100 testers)
- **Closed testing**: For specific tester groups
- **Production**: For public release (requires manual promotion)

To change the track, edit `.github/workflows/deploy-play-store.yml`:

```yaml
track: internal  # Change to: closed, alpha, beta, or production
```

---

## Troubleshooting

### Error: "Service account not authorized"

**Solution:** Make sure you completed Step 1D (Grant Play Console Access) and invited the service account.

### Error: "Package not found"

**Solution:** Verify the `packageName` in the workflow matches your app: `com.cms.sitemanager`

### Error: "Invalid keystore"

**Solution:** 
1. Re-generate the base64 keystore: `base64 -w 0 android/app/cms-release-key.jks`
2. Update the `KEYSTORE_BASE64` secret in GitHub

### Build fails with "Keystore password incorrect"

**Solution:** Double-check `KEYSTORE_PASSWORD` and `KEY_PASSWORD` secrets match your actual passwords.

### Error: "Version code X has already been used"

**Solution:** The workflow uses `github.run_number` for version codes. This should auto-increment. If needed, manually increment version in `pubspec.yaml`.

---

## Security Best Practices

✅ **Never commit these files to Git:**
- `android/app/cms-release-key.jks`
- `android/key.properties`
- `android/app/google-services.json`
- Service account JSON file

✅ **Keep secrets secure:**
- Use GitHub repository secrets (not environment variables)
- Rotate service account keys periodically
- Limit service account permissions to only what's needed

✅ **Review workflow runs:**
- Check GitHub Actions logs for any exposed secrets
- Verify builds before they reach users

---

## Next Steps

1. ✅ Complete all steps above
2. ✅ Test manual deployment via GitHub Actions
3. ✅ Set up branch protection rules (optional)
4. ✅ Configure automatic version bumping (optional)
5. ✅ Add unit/integration tests to workflow (optional)

---

## Support

If you encounter issues:
1. Check GitHub Actions logs for error messages
2. Verify all secrets are set correctly
3. Confirm service account has proper permissions in Play Console
4. Check this guide for troubleshooting steps

**Repository:** https://github.com/planeteyeai/CMS-Solar_App  
**Package Name:** com.cms.sitemanager  
**Current Version:** 12.0.0+4
