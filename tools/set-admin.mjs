// Gives an account the admin claim. Usage (after `firebase login` and ADC):
//   GOOGLE_CLOUD_PROJECT=<project-id> node tools/set-admin.mjs <uid>
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const uid = process.argv[2];
if (!uid) { console.error('Usage: node tools/set-admin.mjs <uid>'); process.exit(1); }
initializeApp();
await getAuth().setCustomUserClaims(uid, { admin: true });
console.log(`admin claim set for ${uid} (sign out and in again to use it)`);
