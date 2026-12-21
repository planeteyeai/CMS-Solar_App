# Quick Auto-Deployment Setup (5 Steps)

## 1. Create Service Account (5 min)
```
Google Play Console → Setup → API access
→ Create new service account → Download JSON key
→ Grant access to SolarOps app
```

## 2. Generate Base64 Secrets (1 min)
```bash
base64 -w 0 android/app/cms-release-key.jks > keystore.txt
base64 -w 0 android/app/google-services.json > google-services.txt
```

## 3. Add 12 GitHub Secrets (10 min)
```
Go to: https://github.com/planeteyeai/CMS-Solar_App/settings/secrets/actions

Required secrets:
✓ GOOGLE_PLAY_SERVICE_ACCOUNT_JSON (paste JSON file contents)
✓ KEYSTORE_BASE64 (paste keystore.txt contents)
✓ GOOGLE_SERVICES_JSON (paste google-services.txt contents)
✓ KEYSTORE_PASSWORD = Mitcon@123
✓ KEY_ALIAS = cms-release
✓ KEY_PASSWORD = Mitcon@123
✓ MIXPANEL_TOKEN = [Get from Mixpanel dashboard]
✓ FIREBASE_API_KEY_ANDROID = AIzaSyD5rkzhz1uIBrNMqM_Ve1QQdcpDFZO-S8E
✓ FIREBASE_APP_ID_ANDROID = 1:497926973820:android:c1d3a65281451fdccb1cf9
✓ FIREBASE_MESSAGING_SENDER_ID = 497926973820
✓ FIREBASE_PROJECT_ID = solarops-b03a4
✓ FIREBASE_STORAGE_BUCKET = solarops-b03a4.firebasestorage.app
```

## 4. Test Workflow (2 min)
```
Go to: https://github.com/planeteyeai/CMS-Solar_App/actions
→ Click "Build & Deploy to Google Play"
→ Click "Run workflow"
→ Select "main" branch
→ Click "Run workflow"
```

## 5. Verify in Play Console (1 min)
```
Google Play Console → SolarOps
→ Testing → Internal testing
→ Check new version appears
```

---

## Future Deployments (Automatic)

Just push to main:
```bash
git add .
git commit -m "New feature"
git push origin main
```

The workflow will automatically:
- Build the app
- Sign with release key
- Upload to Play Store Internal Testing
- Increment version code

---

## Get Mixpanel Token

1. Go to https://mixpanel.com
2. Select SolarOps project
3. Settings → Project Settings
4. Copy "Project Token"

---

## Need Help?

See `AUTO_DEPLOYMENT_SETUP.md` for detailed instructions and troubleshooting.
