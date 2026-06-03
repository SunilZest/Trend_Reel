#!/usr/bin/env node
const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

function parseArgs() {
  const argv = process.argv.slice(2);
  const args = {};
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--key' || a === '-k') {
      args.key = argv[i + 1];
      i++;
    } else if (a === '--project' || a === '-p') {
      args.project = argv[i + 1];
      i++;
    } else if (!args.key) {
      args.key = a;
    } else if (!args.project) {
      args.project = a;
    }
  }
  return args;
}

async function main() {
  const { key: keyPath, project: projectId = 'trend-reel' } = parseArgs();

  if (!keyPath) {
    console.error('Usage: firestore_seed.js --key <path-to-serviceAccountKey.json> [--project projectId]');
    process.exit(1);
  }

  if (!fs.existsSync(keyPath)) {
    console.error('Service account key file not found:', keyPath);
    process.exit(1);
  }

  const serviceAccount = require(path.resolve(keyPath));

  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    projectId: projectId,
  });

  const db = admin.firestore();

  const data = require('./seed_data.json');

  const batch = db.batch();
  const colRef = db.collection('reels');

  data.forEach((item) => {
    const docRef = colRef.doc();
    const createdAt = item.createdAt ? admin.firestore.Timestamp.fromDate(new Date(item.createdAt)) : admin.firestore.FieldValue.serverTimestamp();
    batch.set(docRef, {
      username: item.username,
      profileImage: item.profileImage,
      videoUrl: item.videoUrl,
      caption: item.caption,
      likes: item.likes || 0,
      comments: item.comments || 0,
      createdAt: createdAt,
    });
  });

  await batch.commit();
  console.log('Seed data uploaded to collection `reels`.');
  process.exit(0);
}

main().catch((err) => {
  console.error('Error seeding Firestore:', err);
  process.exit(1);
});
