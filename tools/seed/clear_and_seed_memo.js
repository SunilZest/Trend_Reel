/*
  Clear specified collections and add a single memo document containing 5 YouTube URLs.

  Usage (production):
    1) Place service account JSON locally (do NOT commit it).
    2) npm init -y
    3) npm install firebase-admin
    4) node tools/seed/clear_and_seed_memo.js path/to/serviceAccount.json

  Usage (emulator):
    Set FIRESTORE_EMULATOR_HOST before running, e.g. in PowerShell:
      $env:FIRESTORE_EMULATOR_HOST='localhost:8080'
      node tools/seed/clear_and_seed_memo.js path/to/serviceAccount.json emulator

  The script prompts for confirmation (type YES) before deleting data.
*/

const admin = require('firebase-admin');
const fs = require('fs');

async function promptConfirm() {
  process.stdout.write('WARNING: This will DELETE all documents in `posts` and `reels`. Type YES to continue: ');
  return new Promise((resolve) => {
    process.stdin.setEncoding('utf8');
    process.stdin.once('data', (data) => {
      resolve(String(data).trim() === 'YES');
    });
  });
}

async function deleteCollection(db, colPath) {
  const colRef = db.collection(colPath);
  const snapshot = await colRef.get();
  if (snapshot.empty) {
    console.log(`Collection ${colPath} is already empty.`);
    return;
  }
  console.log(`Deleting ${snapshot.size} documents from ${colPath}...`);
  // Batch delete in chunks of 500
  const batchSize = 500;
  let docs = snapshot.docs;
  while (docs.length > 0) {
    const batch = db.batch();
    const chunk = docs.slice(0, batchSize);
    chunk.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();
    console.log(`Deleted ${chunk.length} docs from ${colPath}`);
    docs = docs.slice(batchSize);
    if (docs.length === 0) break;
  }
}

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 1) {
    console.error('Usage: node tools/seed/clear_and_seed_memo.js <serviceAccount.json> [emulator]');
    process.exit(1);
  }

  const servicePath = args[0];
  const useEmulator = args[1] === 'emulator' || !!process.env.FIRESTORE_EMULATOR_HOST;

  if (!fs.existsSync(servicePath)) {
    console.error('Service account file not found:', servicePath);
    process.exit(1);
  }

  const serviceAccount = require(servicePath);
  admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
  const db = admin.firestore();

  if (useEmulator) {
    console.log('Running against Firestore emulator (ensure FIRESTORE_EMULATOR_HOST is set).');
  } else {
    console.log('Running against production Firestore (service account).');
  }

  const ok = await promptConfirm();
  if (!ok) {
    console.log('Aborted by user. No changes made.');
    process.exit(0);
  }

  try {
    await deleteCollection(db, 'posts');
    await deleteCollection(db, 'reels');

    const videoUrls = [
      'https://www.youtube.com/watch?v=aqz-KE-bpKQ',
      'https://www.youtube.com/watch?v=J---aiyznGQ',
      'https://www.youtube.com/watch?v=M7lc1UVf-VE',
      'https://www.youtube.com/watch?v=kJQP7kiw5Fk',
      'https://www.youtube.com/watch?v=dQw4w9WgXcQ'
    ];

    const memoDoc = {
      title: 'test-video-list',
      videoUrls,
      createdAt: admin.firestore.Timestamp.now(),
    };

    const ref = await db.collection('reels').add(memoDoc);
    console.log('Added memo document to `reels` with id:', ref.id);
    console.log('Done.');
  } catch (e) {
    console.error('Operation failed:', e);
    process.exit(1);
  }
}

main();
