/*
  Production seeder for Firestore using Firebase Admin SDK.
  Usage:
    1) Place your service account JSON in the project (do NOT commit it).
    2) From the repo root run:
       npm init -y
       npm install firebase-admin
       node tools/seed/seed_prod.js path/to/serviceAccount.json 5

  This will write `posts` and `reels` sample documents to your production Firestore.
  WARNING: Running this writes to live project specified by the service account.
*/

const admin = require('firebase-admin');
const fs = require('fs');

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 1) {
    console.error('Usage: node tools/seed/seed_prod.js <serviceAccount.json> [count]');
    process.exit(1);
  }

  const servicePath = args[0];
  const count = parseInt(args[1] || '5', 10);

  if (!fs.existsSync(servicePath)) {
    console.error('Service account file not found:', servicePath);
    process.exit(1);
  }

  const serviceAccount = require(servicePath);

  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });

  const db = admin.firestore();

  console.log('Seeding', count, 'posts and reels...');

  for (let i = 0; i < count; i++) {
    const now = new Date();
    const post = {
      username: `prod_user_${i}`,
      profileImage: `https://picsum.photos/seed/prod_profile${i}/200`,
      imageUrl: `https://picsum.photos/seed/prod_post${i}/800/450`,
      caption: `Production demo post #${i}`,
      likes: Math.floor(Math.random() * 100),
      comments: Math.floor(Math.random() * 20),
      createdAt: admin.firestore.Timestamp.fromDate(new Date(now.getTime() - i * 60000)),
    };

    const pRef = await db.collection('posts').add(post);
    console.log('Post created:', pRef.id);

    const reel = {
      username: `prod_reel_user_${i}`,
      profileImage: `https://picsum.photos/seed/prod_reel_profile${i}/200`,
      videoUrl: 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
      caption: `Production demo reel #${i}`,
      likes: Math.floor(Math.random() * 1000),
      comments: Math.floor(Math.random() * 200),
      createdAt: admin.firestore.Timestamp.fromDate(new Date(now.getTime() - i * 60000)),
    };

    const rRef = await db.collection('reels').add(reel);
    console.log('Reel created:', rRef.id);
  }

  console.log('Seeding complete.');
  process.exit(0);
}

main().catch(err => {
  console.error('Seeder failed:', err);
  process.exit(1);
});
