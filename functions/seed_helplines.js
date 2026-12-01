/**
 * Seeds the Firestore "helplines" collection.
 *
 * Usage:
 *   set GOOGLE_APPLICATION_CREDENTIALS=path\to\serviceAccountKey.json
 *   node functions/seed_helplines.js
 */

const admin = require('firebase-admin');

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  projectId: 'faith-hospital-nagaland',
});

const db = admin.firestore();

const HELPLINES = [
  {
    id: 'helpdesk',
    title: 'Reception / Helpdesk',
    subtitle: 'Old Sewak Road, Dhobinullah, Dimapur',
    phone: '8731819727',
    type: 'helpdesk',
    sortOrder: 1,
    isActive: true,
  },
  {
    id: 'ambulance',
    title: 'Ambulance',
    subtitle: '24/7 Emergency Ambulance Service',
    phone: '8731819727',
    type: 'ambulance',
    sortOrder: 2,
    isActive: true,
  },
];

async function main() {
  const batch = db.batch();
  const col = db.collection('helplines');
  for (const item of HELPLINES) {
    batch.set(col.doc(item.id), item);
  }
  await batch.commit();
  console.log(`Seeded ${HELPLINES.length} documents into Firestore collection "helplines".`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
