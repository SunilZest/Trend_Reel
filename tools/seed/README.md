Firestore seed script

This folder contains a small Node script to upload dummy `reels` documents to your Firebase Firestore.

Steps:

1. In the Firebase Console go to Project Settings → Service accounts → Generate new private key. Save the JSON file (e.g., `serviceAccountKey.json`).
2. Install dependencies in this folder (or globally):

```bash
cd tools/seed
npm init -y
npm install firebase-admin
```


3. Run the script (replace path to your key and optional project id):

```bash
# install deps
npm install

# run directly
node firestore_seed.js --key ./serviceAccountKey.json --project trend-reel

# or via npm script
npm run seed -- --key ./serviceAccountKey.json --project trend-reel

# or install globally to use as CLI
npm link
trend-reel-seed --key ./serviceAccountKey.json --project trend-reel
```

The script will write several documents into the `reels` collection.
