/**
 * Seeds the Firestore "test" collection and uploads test icon images
 * into Firebase Storage under the "test/" folder.
 *
 * Usage:
 *   set GOOGLE_APPLICATION_CREDENTIALS=path\to\serviceAccountKey.json
 *   node functions/seed_lab_tests.js
 */

const admin = require('firebase-admin');
const crypto = require('crypto');

const PROJECT_ID = 'faith-hospital-nagaland';
const BUCKET_NAME = `${PROJECT_ID}.firebasestorage.app`;

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  projectId: PROJECT_ID,
  storageBucket: BUCKET_NAME,
});

const db = admin.firestore();
const bucket = admin.storage().bucket();

const SOURCE_ICONS = {
  neurology:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbrain.png?alt=media&token=c1776064-34e5-427c-a179-2d7e3181daf1',
  orthopedics:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbroken-bone.png?alt=media&token=490b1011-4e20-437a-a214-fd3d8a913f7d',
  nephrology:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fkidneys.png?alt=media&token=3410f847-b364-4fa8-ac84-d39a26f2618d',
  cardiology:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fheart.png?alt=media&token=df1c8bbc-3016-4a21-90b7-e3971471b806',
  dental:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Ftooth-cleaning.png?alt=media&token=eb017bb9-7fca-4dc8-9ac3-6ad7a29b504a',
  gastro:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Flungs.png?alt=media&token=65586eb9-7b6d-42fa-9eea-213cdfbd3217',
  oncology:
    'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Foncology.png?alt=media&token=1900fb36-27d7-43d3-a9af-9d704e206473',
};

const LAB_TESTS = [
  { id: 'mri_tmj', name: 'MRI TMJ', category: 'Head & Neck', price: 9000, description: 'Temporomandibular Joint', iconKey: 'dental' },
  { id: 'mri_brain', name: 'MRI Brain', category: 'Head & Neck', price: 7400, description: 'Complete Brain Scan', iconKey: 'neurology' },
  { id: 'mri_tongue', name: 'MRI Tongue', category: 'Head & Neck', price: 9000, description: 'Tongue & Oral Cavity', iconKey: 'dental' },
  { id: 'mri_nasopharynx', name: 'MRI Nasopharynx', category: 'Head & Neck', price: 9900, description: 'Nasopharyngeal Region', iconKey: 'neurology' },
  { id: 'mri_neck', name: 'MRI Neck', category: 'Head & Neck', price: 9900, description: 'Cervical Neck Region', iconKey: 'neurology' },
  { id: 'mri_orbit', name: 'MRI Orbit', category: 'Head & Neck', price: 9900, description: 'Eye Orbit Imaging', iconKey: 'neurology' },
  { id: 'mri_face', name: 'MRI Face', category: 'Head & Neck', price: 9000, description: 'Facial Structure Scan', iconKey: 'neurology' },
  { id: 'mri_c_spine', name: 'MRI Cervical Spine', category: 'Spine', price: 7400, description: 'C-Spine (Cervical)', iconKey: 'orthopedics' },
  { id: 'mri_d_spine', name: 'MRI Dorsal Spine', category: 'Spine', price: 7400, description: 'D-Spine (Thoracic)', iconKey: 'orthopedics' },
  { id: 'mri_ls_spine', name: 'MRI LS Spine', category: 'Spine', price: 7400, description: 'Lumbar-Sacral Spine', iconKey: 'orthopedics' },
  { id: 'mri_breast', name: 'MRI Breast', category: 'Body', price: 9000, description: 'Bilateral Breast Scan', iconKey: 'oncology' },
  { id: 'mri_pelvis', name: 'MRI Pelvis', category: 'Body', price: 9000, description: 'Pelvic Region Imaging', iconKey: 'nephrology' },
  { id: 'mri_prostate', name: 'MRI Prostate', category: 'Body', price: 8900, description: 'Prostate Gland Scan', iconKey: 'nephrology' },
  { id: 'mri_abdomen', name: 'MRI Whole Abdomen', category: 'Body', price: 9900, description: 'Complete Abdominal Scan', iconKey: 'gastro' },
  { id: 'mri_angiogram', name: 'MRI Angiogram', category: 'Vascular', price: 9900, description: 'Blood Vessel Imaging', iconKey: 'cardiology' },
  { id: 'mri_venography', name: 'MRI Venography', category: 'Vascular', price: 9900, description: 'Venous System Imaging', iconKey: 'cardiology' },
  { id: 'mri_ankle', name: 'MRI Ankle Joint', category: 'Joints & Extremities', price: 9900, description: 'Ankle Joint', iconKey: 'orthopedics' },
  { id: 'mri_elbow', name: 'MRI Elbow Joint', category: 'Joints & Extremities', price: 9900, description: 'Elbow Joint', iconKey: 'orthopedics' },
  { id: 'mri_hip', name: 'MRI Hip Joint', category: 'Joints & Extremities', price: 9900, description: 'Hip Joint', iconKey: 'orthopedics' },
  { id: 'mri_knee', name: 'MRI Knee Joint', category: 'Joints & Extremities', price: 9900, description: 'Knee Joint', iconKey: 'orthopedics' },
  { id: 'mri_shoulder', name: 'MRI Shoulder (R/L)', category: 'Joints & Extremities', price: 9900, description: 'Right / Left Shoulder', iconKey: 'orthopedics' },
  { id: 'mri_hand_thigh_leg_foot', name: 'MRI Hand/Thigh/Leg/Foot', category: 'Joints & Extremities', price: 9900, description: 'Extremity Imaging', iconKey: 'orthopedics' },
];

async function uploadIconsToLabTestsStorage() {
  const uploadedUrls = {};
  for (const [key, sourceUrl] of Object.entries(SOURCE_ICONS)) {
    const res = await fetch(sourceUrl);
    if (!res.ok) {
      throw new Error(`Failed to fetch icon ${key}: ${res.status}`);
    }
    const buf = Buffer.from(await res.arrayBuffer());
    const destPath = `test/${key}.png`;
    const token = crypto.randomUUID();
    const file = bucket.file(destPath);
    await file.save(buf, {
      metadata: {
        contentType: 'image/png',
        metadata: { firebaseStorageDownloadTokens: token },
      },
    });
    const encodedPath = encodeURIComponent(destPath);
    uploadedUrls[key] =
      `https://firebasestorage.googleapis.com/v0/b/${BUCKET_NAME}/o/${encodedPath}?alt=media&token=${token}`;
    console.log(`Uploaded gs://${BUCKET_NAME}/${destPath}`);
  }
  return uploadedUrls;
}

async function main() {
  const iconUrls = await uploadIconsToLabTestsStorage();
  const batch = db.batch();
  const col = db.collection('test');

  LAB_TESTS.forEach((test, index) => {
    const docRef = col.doc(test.id);
    batch.set(docRef, {
      id: test.id,
      name: test.name,
      category: test.category,
      price: test.price,
      description: test.description,
      iconUrl: iconUrls[test.iconKey],
      isActive: true,
      sortOrder: index + 1,
    });
  });

  await batch.commit();
  console.log(`Seeded ${LAB_TESTS.length} documents into Firestore collection "test".`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
