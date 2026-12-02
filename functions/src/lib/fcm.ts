import { Firestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { Pusher } from './notify';

/** Sends pushes through Firebase Cloud Messaging to every device of the user. */
export function fcmPusher(db: Firestore): Pusher {
  return {
    async send(uid, m) {
      const devices = await db.collection(`users/${uid}/devices`).get();
      const tokens = devices.docs.map((d) => d.get('fcmToken') as string).filter(Boolean);
      if (tokens.length === 0) return;
      await getMessaging().sendEachForMulticast({
        tokens,
        notification: { title: m.title, body: m.body },
        data: { link: m.link, channel: m.channel },
        android: { notification: { channelId: m.channel } },
      });
    },
  };
}
